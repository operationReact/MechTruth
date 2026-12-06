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
    @ExceptionHandler(DataAccessException.class) ResponseEntity<Map<String,String>> databaseError(DataAccessException e){
        Throwable cause=e.getMostSpecificCause();
        String state=cause instanceof SQLException s?s.getSQLState():"";
        HttpStatus status=switch(state==null?"":state){case "42501"->HttpStatus.FORBIDDEN;case "40001"->HttpStatus.CONFLICT;case "23514","23502","23503","23505","22023","22P02","22003"->HttpStatus.BAD_REQUEST;default->HttpStatus.INTERNAL_SERVER_ERROR;};
        return ResponseEntity.status(status).body(Map.of("error",status.getReasonPhrase()));
    }
}
