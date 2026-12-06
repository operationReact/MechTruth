package in.mechtruth.catalogue;
import java.util.*;
import java.time.OffsetDateTime;
import java.sql.SQLException;
import org.springframework.context.annotation.Profile;
import org.springframework.dao.DataAccessException;
import org.springframework.http.*;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.security.core.Authentication;
import org.springframework.security.web.csrf.CsrfToken;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

@RestController
@Profile("operations")
class OperationsController {
    private final JdbcTemplate db;
    OperationsController(JdbcTemplate db){this.db=db;}
    private String subject(Authentication a){return a.getName();}
    private String role(Authentication a){return a.getAuthorities().stream().map(x->x.getAuthority()).filter(x->x.startsWith("ROLE_OPS_")).map(x->x.substring(9)).findFirst().orElseThrow(()->new ResponseStatusException(HttpStatus.FORBIDDEN));}
    record Vehicle(Long modelId,String reportedVehicle,Short reportedYear){}
    record Booking(Long vehicleId,UUID requestKey,String serviceType,String issueDescription,OffsetDateTime requestedSlot){}
    record Transition(Integer expectedVersion,String nextStatus,Long technicianId,String note){}
    @GetMapping("/health") Map<String,String> health(){db.queryForObject("SELECT 1",Integer.class);return Map.of("status","UP");}
    @GetMapping("/api/v1/ops/csrf") Map<String,String> csrf(CsrfToken token){return Map.of("header",token.getHeaderName(),"token",token.getToken());}
    @GetMapping("/api/v1/ops/vehicles") Object vehicles(Authentication a){return db.queryForList("SELECT * FROM service_api.list_vehicles(?)",subject(a));}
    @PostMapping(value="/api/v1/ops/vehicles",consumes=MediaType.APPLICATION_JSON_VALUE)
    Object createVehicle(Authentication a,@RequestBody Vehicle v){return Map.of("id",db.queryForObject("SELECT service_api.add_vehicle(?,?::bigint,?,?::smallint)",Long.class,subject(a),v.modelId(),v.reportedVehicle(),v.reportedYear()));}
    @GetMapping("/api/v1/ops/bookings") Object bookings(Authentication a,@RequestParam(defaultValue="50") int limit,@RequestParam(defaultValue="0") int offset){
        return db.queryForList("SELECT * FROM service_api.list_bookings(?,?,?,?)",subject(a),role(a),limit,offset);
    }
    @PostMapping(value="/api/v1/ops/bookings",consumes=MediaType.APPLICATION_JSON_VALUE)
    Object request(Authentication a,@RequestBody Booking b){
        if(b.vehicleId()==null||b.requestKey()==null)throw new ResponseStatusException(HttpStatus.BAD_REQUEST);
        return Map.of("id",db.queryForObject("SELECT service_api.request_booking(?,?::bigint,?::uuid,?,?,?::timestamptz)",Long.class,subject(a),b.vehicleId(),b.requestKey().toString(),b.serviceType(),b.issueDescription(),b.requestedSlot()));
    }
    @GetMapping("/api/v1/ops/technicians") Object technicians(Authentication a){return db.queryForList("SELECT * FROM service_api.list_technicians(?)",subject(a));}
    @GetMapping("/api/v1/ops/bookings/{id}/events") Object events(Authentication a,@PathVariable long id){return db.queryForList("SELECT * FROM service_api.booking_events(?,?,?)",subject(a),role(a),id);}
    @PostMapping(value="/api/v1/ops/bookings/{id}/transition",consumes=MediaType.APPLICATION_JSON_VALUE)
    Object advance(Authentication a,@PathVariable long id,@RequestBody Transition t){
        if(t.expectedVersion()==null||t.expectedVersion()<0)throw new ResponseStatusException(HttpStatus.BAD_REQUEST);
        return Map.of("version",db.queryForObject("SELECT service_api.advance_booking(?,?,?,?::integer,?,?::bigint,?)",Integer.class,subject(a),role(a),id,t.expectedVersion(),t.nextStatus(),t.technicianId(),t.note()));
    }
    record Inspection(Integer expectedVersion,Integer odometerKm,String findings){}
    record Quote(Integer expectedVersion,Long inspectionId,String workshopLabel,OffsetDateTime expiresAt,String linesJson){}
    record Decision(Integer expectedVersion,Long targetId,String decision,Long amountPaise){}
    record QuoteRef(Integer expectedVersion,Long quotationId){}
    record Change(Integer expectedVersion,String description,Long amountPaise,OffsetDateTime expiresAt){}
    record Note(Integer expectedVersion,String note){}
    record Assignment(Integer expectedVersion,Long inspectorId){}
    record Quality(Integer expectedVersion,Long completionId,String result,String findings){}
    record Charge(Integer expectedVersion,Long finalAmountPaise){}
    record Handover(Integer expectedVersion,Integer odometerKm,String note){}
    record Version(Integer expectedVersion){}
    private int version(Integer v){if(v==null||v<0)throw new ResponseStatusException(HttpStatus.BAD_REQUEST);return v;}
    @GetMapping(value="/api/v1/ops/bookings/{id}/detail",produces=MediaType.APPLICATION_JSON_VALUE)
    String detail(Authentication a,@PathVariable long id){return db.queryForObject("SELECT service_api.booking_detail(?,?,?)",String.class,subject(a),role(a),id);}
    @GetMapping("/api/v1/ops/quality-queue") Object qualityQueue(Authentication a){return db.queryForList("SELECT * FROM service_api.quality_queue(?)",subject(a));}
    @PostMapping(value="/api/v1/ops/bookings/{id}/inspection",consumes=MediaType.APPLICATION_JSON_VALUE)
    Object record_inspection(Authentication a,@PathVariable long id,@RequestBody Inspection b){
        return Map.of("id",db.queryForObject("SELECT service_api.record_inspection(?,?,?,?::integer,?)",Long.class,subject(a),id,version(b.expectedVersion()),b.odometerKm(),b.findings()));
    }
    @PostMapping(value="/api/v1/ops/bookings/{id}/quotation",consumes=MediaType.APPLICATION_JSON_VALUE)
    Object submit_quotation(Authentication a,@PathVariable long id,@RequestBody Quote b){
        if(b.linesJson()==null||b.linesJson().length()>100000)throw new ResponseStatusException(HttpStatus.BAD_REQUEST);
        return Map.of("id",db.queryForObject("SELECT service_api.submit_quotation(?,?,?,?,?,?,?::jsonb)",Long.class,subject(a),id,version(b.expectedVersion()),b.inspectionId(),b.workshopLabel(),b.expiresAt(),b.linesJson()));
    }
    @PostMapping(value="/api/v1/ops/bookings/{id}/quotation-decision",consumes=MediaType.APPLICATION_JSON_VALUE)
    Object decide_quotation(Authentication a,@PathVariable long id,@RequestBody Decision b){
        return Map.of("version",db.queryForObject("SELECT service_api.decide_quotation(?,?,?,?,?,?)",Integer.class,subject(a),id,version(b.expectedVersion()),b.targetId(),b.decision(),b.amountPaise()));
    }
    @PostMapping(value="/api/v1/ops/bookings/{id}/repair-start",consumes=MediaType.APPLICATION_JSON_VALUE)
    Object start_repair(Authentication a,@PathVariable long id,@RequestBody QuoteRef b){
        return Map.of("version",db.queryForObject("SELECT service_api.start_repair(?,?,?,?)",Integer.class,subject(a),id,version(b.expectedVersion()),b.quotationId()));
    }
    @PostMapping(value="/api/v1/ops/bookings/{id}/change-order",consumes=MediaType.APPLICATION_JSON_VALUE)
    Object propose_change(Authentication a,@PathVariable long id,@RequestBody Change b){
        return Map.of("id",db.queryForObject("SELECT service_api.propose_change(?,?,?,?,?,?)",Long.class,subject(a),id,version(b.expectedVersion()),b.description(),b.amountPaise(),b.expiresAt()));
    }
    @PostMapping(value="/api/v1/ops/bookings/{id}/change-decision",consumes=MediaType.APPLICATION_JSON_VALUE)
    Object decide_change(Authentication a,@PathVariable long id,@RequestBody Decision b){
        return Map.of("version",db.queryForObject("SELECT service_api.decide_change(?,?,?,?,?,?)",Integer.class,subject(a),id,version(b.expectedVersion()),b.targetId(),b.decision(),b.amountPaise()));
    }
    @PostMapping(value="/api/v1/ops/bookings/{id}/repair-completion",consumes=MediaType.APPLICATION_JSON_VALUE)
    Object complete_repair(Authentication a,@PathVariable long id,@RequestBody Note b){
        return Map.of("id",db.queryForObject("SELECT service_api.complete_repair(?,?,?,?)",Long.class,subject(a),id,version(b.expectedVersion()),b.note()));
    }
    @PostMapping(value="/api/v1/ops/bookings/{id}/quality-assignment",consumes=MediaType.APPLICATION_JSON_VALUE)
    Object assign_quality(Authentication a,@PathVariable long id,@RequestBody Assignment b){
        return Map.of("version",db.queryForObject("SELECT service_api.assign_quality(?,?,?,?)",Integer.class,subject(a),id,version(b.expectedVersion()),b.inspectorId()));
    }
    @PostMapping(value="/api/v1/ops/bookings/{id}/quality-check",consumes=MediaType.APPLICATION_JSON_VALUE)
    Object check_quality(Authentication a,@PathVariable long id,@RequestBody Quality b){
        return Map.of("version",db.queryForObject("SELECT service_api.check_quality(?,?,?,?,?,?)",Integer.class,subject(a),id,version(b.expectedVersion()),b.completionId(),b.result(),b.findings()));
    }
    @PostMapping(value="/api/v1/ops/bookings/{id}/final-charge",consumes=MediaType.APPLICATION_JSON_VALUE)
    Object issue_final_invoice(Authentication a,@PathVariable long id,@RequestBody Charge b){
        return Map.of("id",db.queryForObject("SELECT service_api.issue_final_invoice(?,?,?,?)",Long.class,subject(a),id,version(b.expectedVersion()),b.finalAmountPaise()));
    }
    @PostMapping(value="/api/v1/ops/bookings/{id}/return",consumes=MediaType.APPLICATION_JSON_VALUE)
    Object record_return(Authentication a,@PathVariable long id,@RequestBody Handover b){
        return Map.of("version",db.queryForObject("SELECT service_api.record_return(?,?,?,?::integer,?)",Integer.class,subject(a),id,version(b.expectedVersion()),b.odometerKm(),b.note()));
    }
    @PostMapping(value="/api/v1/ops/bookings/{id}/return-ack",consumes=MediaType.APPLICATION_JSON_VALUE)
    Object acknowledge_return(Authentication a,@PathVariable long id,@RequestBody Version b){
        return Map.of("version",db.queryForObject("SELECT service_api.acknowledge_return(?,?,?)",Integer.class,subject(a),id,version(b.expectedVersion())));
    }
    @ExceptionHandler(DataAccessException.class) ResponseEntity<Map<String,String>> databaseError(DataAccessException e){
        Throwable cause=e.getMostSpecificCause();
        String state=cause instanceof SQLException s?s.getSQLState():"";
        HttpStatus status=switch(state==null?"":state){case "42501"->HttpStatus.FORBIDDEN;case "40001"->HttpStatus.CONFLICT;case "23514","23502","23503","23505","22023","22P02","22003"->HttpStatus.BAD_REQUEST;default->HttpStatus.INTERNAL_SERVER_ERROR;};
        return ResponseEntity.status(status).body(Map.of("error",status.getReasonPhrase()));
    }
}
