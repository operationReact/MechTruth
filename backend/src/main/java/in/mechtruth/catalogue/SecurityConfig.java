package in.mechtruth.catalogue;

import jakarta.servlet.DispatcherType;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpMethod;
import org.springframework.security.config.Customizer;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.web.SecurityFilterChain;

@org.springframework.context.annotation.Profile("!operations")
@Configuration
class SecurityConfig {
    @Bean
    SecurityFilterChain catalogueSecurity(HttpSecurity http) throws Exception {
        return http
            .authorizeHttpRequests(a -> a
                .dispatcherTypeMatchers(DispatcherType.ERROR).permitAll()
                .requestMatchers(HttpMethod.GET, "/health").permitAll()
                .requestMatchers(HttpMethod.GET, "/api/v1/catalogue/**", "/control-center/index.html", "/control-center/dashboard.css", "/control-center/dashboard.js", "/vehicle-explorer/index.html", "/vehicle-explorer/explorer.css", "/vehicle-explorer/explorer.js").hasRole("CATALOGUE_READER")
                .anyRequest().denyAll())
            .httpBasic(Customizer.withDefaults())
            .sessionManagement(s -> s.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
            .build();
    }
}
