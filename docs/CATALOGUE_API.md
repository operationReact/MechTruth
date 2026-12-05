# MechTruth read-only catalogue API
Java 21, Spring Boot 4.0.10, PostgreSQL JDBC. The API is an internal development foundation, not a public production deployment.

Prerequisites: V7 migrations applied, dedicated database LOGIN granted the NOLOGIN group defined in database/roles/catalogue_reader.sql (do not use RDS master credentials), Java 21 and Maven. Set DATABASE_JDBC_URL, DATABASE_USER, DATABASE_PASSWORD, CATALOGUE_API_USER, CATALOGUE_API_PASSWORD. Local server binds 127.0.0.1:8080. Run mvn -f backend/pom.xml spring-boot:run. Use HTTPS and authenticated network ingress before remote deployment; Basic authentication is temporary internal access, not customer/technician identity or RBAC. Never commit real credentials.

GET /health (unauthenticated readiness)
GET /api/v1/catalogue/summary
GET /api/v1/catalogue/manufacturers?q=
GET /api/v1/catalogue/models?manufacturerId=&q=&observedYear=
GET /api/v1/catalogue/models/{id}/observations
GET /api/v1/catalogue/models/{id}/variants
GET /api/v1/catalogue/systems
GET /api/v1/catalogue/components?system=BRAKES&assembly=&q=
GET /api/v1/catalogue/oem-references?q=&component=
GET /api/v1/catalogue/coverage

List endpoints return items, limit, offset, hasMore (maximum limit 100, offset 10000). Search is case-insensitive substring match, parameterized. Model filters use observed year, not model-year applicability. All responses retain explicit evidence/applicability status. OEM references are reference-only, never fitment or purchase recommendations; denied sources are hidden. No raw source payloads, price estimates or write operations exposed. Full user authorization, approved licensed feed access, production deployment and exact vehicle-specific fitments are still outstanding.
