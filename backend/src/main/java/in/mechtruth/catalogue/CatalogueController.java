package in.mechtruth.catalogue;

import java.util.HashMap;
import java.util.List;
import java.util.Map;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

@org.springframework.context.annotation.Profile("!operations")
@RestController
class CatalogueController {
    private final NamedParameterJdbcTemplate db;
    CatalogueController(NamedParameterJdbcTemplate db) { this.db = db; }

    record Page(List<Map<String,Object>> items, int limit, int offset, boolean hasMore) {}

    private static String filter(String s) {
        if (s == null) return "";
        String t = s.strip();
        if (t.length() > 120) throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Filter too long");
        return t;
    }
    private static Map<String,Object> params(Object... args) {
        Map<String,Object> p = new HashMap<>();
        for (int i = 0; i < args.length; i += 2) p.put((String) args[i], args[i+1]);
        return p;
    }
    private Page page(String sql, Map<String,Object> p, int limit, int offset) {
        if (limit < 1 || limit > 100 || offset < 0 || offset > 10000)
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Invalid pagination");
        p.put("limit", limit+1); p.put("offset",offset);
        var rows = db.queryForList(sql+" LIMIT :limit OFFSET :offset", p);
        return new Page(rows.subList(0,Math.min(rows.size(),limit)),limit,offset,rows.size()>limit);
    }
    private void requireModel(long id) {
        if (!Boolean.TRUE.equals(db.queryForObject("SELECT EXISTS(SELECT 1 FROM catalogue.vehicle_model WHERE id=:id)", Map.of("id",id),Boolean.class)))
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Unknown model");
    }
    @GetMapping("/health")
    Map<String,String> health() {
        db.queryForObject("SELECT 1", Map.of(),Integer.class);
        return Map.of("status","UP");
    }
    @GetMapping("/api/v1/catalogue/summary")
    Map<String,Object> summary() {
        return db.queryForMap("""
            SELECT (SELECT count(*) FROM catalogue.manufacturer) AS manufacturers,
              (SELECT count(*) FROM catalogue.vehicle_model) AS model_families,
              (SELECT count(*) FROM catalogue.vehicle_market_observation) AS market_observations,
              (SELECT count(*) FROM catalogue.variant_observation) AS variant_observations,
              (SELECT count(*) FROM catalogue.component_category WHERE parent_id IS NULL) AS vehicle_systems,
              (SELECT count(*) FROM catalogue.component_category WHERE parent_id IS NOT NULL) AS assembly_groups,
              (SELECT count(*) FROM catalogue.component_master) AS generic_components,
              (SELECT count(*) FROM catalogue.oem_reference_discovery WHERE feed_permission <> 'DENIED') AS oem_references,
              (SELECT count(*) FROM catalogue.verified_fitment_candidates) AS verified_fitment_candidates,
              (SELECT count(*) FROM catalogue.india_observation_year_coverage WHERE evidence_records>0) AS years_with_evidence,
              'DISCOVERY_NOT_COMPLETE_COVERAGE'::text AS coverage_status
            """,Map.of());
    }
    @GetMapping("/api/v1/catalogue/manufacturers")
    Page manufacturers(@RequestParam(defaultValue="") String q,@RequestParam(defaultValue="50") int limit,@RequestParam(defaultValue="0") int offset) {
        return page("""
            SELECT m.id,m.name,count(v.id) AS model_families
            FROM catalogue.manufacturer m LEFT JOIN catalogue.vehicle_model v ON v.manufacturer_id=m.id
            WHERE strpos(lower(m.name),lower(:q))>0 OR :q=''
            GROUP BY m.id,m.name ORDER BY m.name,m.id
            """,params("q",filter(q)),limit,offset);
    }
    @GetMapping("/api/v1/catalogue/models")
    Page models(@RequestParam(required=false) Long manufacturerId,@RequestParam(defaultValue="") String q,
                @RequestParam(required=false) Integer observedYear,@RequestParam(defaultValue="50") int limit,@RequestParam(defaultValue="0") int offset) {
        if (observedYear!=null && (observedYear<2012 || observedYear>2026))
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST,"Year outside discovery scope");
        return page("""
            SELECT v.id,v.name,m.id AS manufacturer_id,m.name AS manufacturer,
              'MARKET_DISCOVERY'::text AS status
            FROM catalogue.vehicle_model v JOIN catalogue.manufacturer m ON m.id=v.manufacturer_id
            WHERE (CAST(:maker AS bigint) IS NULL OR m.id=CAST(:maker AS bigint))
              AND (:q='' OR strpos(lower(v.name),lower(:q))>0)
              AND (CAST(:year AS integer) IS NULL OR EXISTS (
                SELECT 1 FROM catalogue.vehicle_market_observation o WHERE o.model_id=v.id AND o.observed_year=CAST(:year AS integer)))
            ORDER BY m.name,v.name,v.id
            """,params("maker",manufacturerId,"q",filter(q),"year",observedYear),limit,offset);
    }
    @GetMapping("/api/v1/catalogue/models/{id}/profile")
    Map<String,Object> profile(@PathVariable long id) {
        requireModel(id);
        return db.queryForMap("""
            SELECT v.id,v.name,m.name AS manufacturer,
              (SELECT count(*) FROM catalogue.market_evidence_worklist w WHERE w.observation_id IN
                  (SELECT o.id FROM catalogue.vehicle_market_observation o WHERE o.model_id=v.id)) AS market_observations,
              (SELECT count(*) FROM catalogue.market_evidence_worklist w WHERE w.audit_status='SUPPORTED'
                  AND w.observation_id IN (SELECT o.id FROM catalogue.vehicle_market_observation o WHERE o.model_id=v.id)) AS supported_market_observations,
              (SELECT count(*) FROM catalogue.variant_observation t JOIN catalogue.vehicle_market_observation o ON o.id=t.market_observation_id WHERE o.model_id=v.id) AS variant_observations,
              (SELECT count(*) FROM catalogue.powertrain_discovery p WHERE p.model_id=v.id) AS powertrain_observations,
              'DISCOVERY_ONLY'::text AS applicability
            FROM catalogue.vehicle_model v JOIN catalogue.manufacturer m ON m.id=v.manufacturer_id
            WHERE v.id=:id
            """,params("id",id));
    }
    @GetMapping("/api/v1/catalogue/models/{id}/observations")
    Page observations(@PathVariable long id,@RequestParam(defaultValue="50") int limit,@RequestParam(defaultValue="0") int offset) {
        requireModel(id);
        return page("""
            SELECT o.id,o.observed_year,o.evidence_kind,o.source_url,o.market,w.audit_status,
              'NOT_PRODUCTION_MODEL_YEAR'::text AS status
            FROM catalogue.vehicle_market_observation o JOIN catalogue.market_evidence_worklist w ON w.observation_id=o.id
            WHERE o.model_id=:id ORDER BY o.observed_year,o.evidence_kind,o.id
            """,params("id",id),limit,offset);
    }
    @GetMapping("/api/v1/catalogue/models/{id}/variants")
    Page variants(@PathVariable long id,@RequestParam(defaultValue="50") int limit,@RequestParam(defaultValue="0") int offset) {
        requireModel(id);
        return page("""
            SELECT v.id,v.generation_label,v.trim_name,v.fuel_label,v.engine_label,v.transmission_label,o.observed_year,o.source_url,w.audit_status,
              'OBSERVATION_ONLY'::text AS status
            FROM catalogue.variant_observation v JOIN catalogue.vehicle_market_observation o ON o.id=v.market_observation_id
            JOIN catalogue.market_evidence_worklist w ON w.observation_id=o.id
            WHERE o.model_id=:id ORDER BY o.observed_year,v.trim_name,v.fuel_label,v.transmission_label,v.id
            """,params("id",id),limit,offset);
    }
    @GetMapping("/api/v1/catalogue/models/{id}/powertrains")
    Page powertrains(@PathVariable long id,@RequestParam(defaultValue="50") int limit,@RequestParam(defaultValue="0") int offset) {
        requireModel(id);
        return page("""
            SELECT id,observed_year,engine_code,engine_label,fuel,transmission_label,source_url,audit_status,status
            FROM catalogue.powertrain_discovery WHERE model_id=:id ORDER BY observed_year,engine_code,transmission_label,id
            """,params("id",id),limit,offset);
    }
    @GetMapping("/api/v1/catalogue/systems")
    Page systems(@RequestParam(defaultValue="50") int limit,@RequestParam(defaultValue="0") int offset) {
        return page("""
            SELECT code,name FROM catalogue.component_category WHERE parent_id IS NULL ORDER BY name,code
            """,params(),limit,offset);
    }
    @GetMapping("/api/v1/catalogue/components")
    Page components(@RequestParam(defaultValue="") String system,@RequestParam(defaultValue="") String assembly,
                    @RequestParam(defaultValue="") String q,@RequestParam(defaultValue="50") int limit,@RequestParam(defaultValue="0") int offset) {
        return page("""
            SELECT b.*,'GENERIC_NOT_VEHICLE_SPECIFIC'::text AS applicability
            FROM catalogue.component_browse b
            WHERE (:system='' OR b.system_code=upper(:system)) AND (:assembly='' OR b.assembly_code=upper(:assembly))
              AND (:q='' OR strpos(lower(b.component_name),lower(:q))>0 OR strpos(lower(b.component_code),lower(:q))>0
                OR EXISTS(SELECT 1 FROM catalogue.component_alias a JOIN catalogue.component_master c ON c.id=a.component_id
                           WHERE c.code=b.component_code AND strpos(lower(a.alias),lower(:q))>0))
            ORDER BY b.system_code,b.assembly_code,b.component_name,b.component_code
            """,params("system",filter(system),"assembly",filter(assembly),"q",filter(q)),limit,offset);
    }
    @GetMapping("/api/v1/catalogue/oem-references")
    Page references(@RequestParam(defaultValue="") String q,@RequestParam(defaultValue="") String component,
                    @RequestParam(defaultValue="50") int limit,@RequestParam(defaultValue="0") int offset) {
        return page("""
            SELECT * FROM catalogue.oem_reference_discovery
            WHERE feed_permission<>'DENIED' AND (:component='' OR component_code=upper(:component))
            AND (:q='' OR strpos(lower(part_number),lower(:q))>0 OR strpos(lower(part_name),lower(:q))>0)
            ORDER BY manufacturer_name,part_number,id
            """,params("q",filter(q),"component",filter(component)),limit,offset);
    }
    @GetMapping("/api/v1/catalogue/client-imports")
    Page clientImports(@RequestParam(defaultValue="20") int limit,@RequestParam(defaultValue="0") int offset) {
        return page("""
            SELECT batch_id,received_at,staged_rows,staged_brands,in_scope_rows,in_scope_brands,out_of_scope_rows,
                exact_matches,grouped_review,unmatched_review,publication_status,identity_candidates,
                existing_identity_hints,pending_candidates,reviewed_candidates,audit_events
            FROM catalogue.client_review_summary ORDER BY batch_id DESC
            """,params(),limit,offset);
    }
    @GetMapping("/api/v1/catalogue/evidence-audit")
    Map<String,Object> evidenceAudit() {
        return db.queryForMap("SELECT * FROM catalogue.market_evidence_audit_summary",Map.of());
    }
    @GetMapping("/api/v1/catalogue/coverage")
    List<Map<String,Object>> coverage() {
        return db.queryForList("SELECT *, 'EVIDENCE_ONLY'::text AS status FROM catalogue.india_observation_year_coverage ORDER BY year",Map.of());
    }
}
