package in.mechtruth.catalogue;
import java.util.ArrayList;
import java.util.HashSet;
import org.springframework.context.annotation.*;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpMethod;
import org.springframework.security.config.Customizer;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.core.userdetails.*;
import org.springframework.security.provisioning.InMemoryUserDetailsManager;
import org.springframework.security.web.SecurityFilterChain;
import jakarta.servlet.DispatcherType;

@Configuration
@Profile("operations")
class OperationsSecurity {
    @Bean UserDetailsService operationsUsers(@Value("${OPS_USERS}") String records) {
        var users=new ArrayList<UserDetails>();
        var names=new HashSet<String>();
        for(String row:records.split(";")) {
            String[] f=row.split("\\|",-1);
            if(f.length!=3 || !f[0].matches("[A-Za-z0-9_.@-]{1,120}") ||
                !java.util.Set.of("CUSTOMER","TECHNICIAN","DISPATCHER").contains(f[1]) ||
                !f[2].matches("\\{bcrypt\\}\\$2[aby]\\$[0-9]{2}\\$[./A-Za-z0-9]{53}") || !names.add(f[0]))
                throw new IllegalArgumentException("Invalid operations account configuration");
            users.add(User.withUsername(f[0]).password(f[2]).roles("OPS_"+f[1]).build());
        }
        if(users.isEmpty()) throw new IllegalArgumentException("Operations accounts required");
        return new InMemoryUserDetailsManager(users);
    }
    @Bean SecurityFilterChain operationsFilterChain(HttpSecurity http) throws Exception {
        return http.authorizeHttpRequests(a->a
           .dispatcherTypeMatchers(DispatcherType.ERROR).permitAll()
           .requestMatchers(HttpMethod.GET,"/health").permitAll()
           .requestMatchers(HttpMethod.GET,"/api/v1/ops/vehicles").hasRole("OPS_CUSTOMER")
           .requestMatchers(HttpMethod.POST,"/api/v1/ops/vehicles","/api/v1/ops/bookings").hasRole("OPS_CUSTOMER")
           .requestMatchers(HttpMethod.GET,"/api/v1/ops/technicians").hasRole("OPS_DISPATCHER")
           .requestMatchers(HttpMethod.GET,"/api/v1/ops/csrf","/api/v1/ops/bookings","/api/v1/ops/bookings/*/events").hasAnyRole("OPS_CUSTOMER","OPS_TECHNICIAN","OPS_DISPATCHER")
           .requestMatchers(HttpMethod.POST,"/api/v1/ops/bookings/*/transition").hasAnyRole("OPS_CUSTOMER","OPS_TECHNICIAN","OPS_DISPATCHER")
           .requestMatchers(HttpMethod.GET,"/api/v1/ops/bookings/*/detail").hasAnyRole("OPS_CUSTOMER","OPS_TECHNICIAN","OPS_DISPATCHER")
           .requestMatchers(HttpMethod.GET,"/api/v1/ops/quality-queue").hasRole("OPS_TECHNICIAN")
           .requestMatchers(HttpMethod.POST,"/api/v1/ops/bookings/*/quotation-decision","/api/v1/ops/bookings/*/change-decision","/api/v1/ops/bookings/*/return-ack").hasRole("OPS_CUSTOMER")
           .requestMatchers(HttpMethod.POST,"/api/v1/ops/bookings/*/quality-assignment").hasRole("OPS_DISPATCHER")
           .requestMatchers(HttpMethod.POST,"/api/v1/ops/bookings/*/inspection","/api/v1/ops/bookings/*/quotation","/api/v1/ops/bookings/*/repair-start","/api/v1/ops/bookings/*/change-order","/api/v1/ops/bookings/*/repair-completion","/api/v1/ops/bookings/*/quality-check","/api/v1/ops/bookings/*/final-charge","/api/v1/ops/bookings/*/return").hasRole("OPS_TECHNICIAN")
           .anyRequest().denyAll())
           .httpBasic(Customizer.withDefaults())
           .sessionManagement(s->s.sessionCreationPolicy(SessionCreationPolicy.IF_REQUIRED))
           .build();
    }
}
