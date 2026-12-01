package tn.khomsa.api.common;

import java.util.Map;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class RootController {

    @GetMapping("/")
    public Map<String, String> root() {
        return Map.of(
                "application", "Khomsa API",
                "status", "ok",
                "health", "/api/health");
    }
}
