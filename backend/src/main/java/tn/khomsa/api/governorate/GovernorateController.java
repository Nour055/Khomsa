package tn.khomsa.api.governorate;

import java.util.List;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.server.ResponseStatusException;

@RestController
@RequestMapping("/api/governorates")
public class GovernorateController {

    private final GovernorateRepository governorateRepository;

    public GovernorateController(GovernorateRepository governorateRepository) {
        this.governorateRepository = governorateRepository;
    }

    @GetMapping
    public List<GovernorateResponse> list() {
        return governorateRepository.findAllByOrderByNameAsc().stream()
                .map(GovernorateResponse::from)
                .toList();
    }

    @GetMapping("/{id}")
    public GovernorateResponse getById(@PathVariable Long id) {
        Governorate governorate = governorateRepository.findById(id)
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.NOT_FOUND, "Gouvernorat introuvable"));
        return GovernorateResponse.from(governorate);
    }
}
