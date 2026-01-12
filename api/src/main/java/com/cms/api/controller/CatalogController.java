package com.cms.api.controller;

import com.cms.api.dto.ProgramResponse;
import com.cms.api.entity.Program;
import com.cms.api.repository.ProgramRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.http.CacheControl;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.UUID;
import java.util.concurrent.TimeUnit;

@RestController
@RequestMapping("/api/catalog")
@RequiredArgsConstructor
@Slf4j
public class CatalogController {

    private final ProgramRepository programRepository;

    @GetMapping("/programs")
    public ResponseEntity<Page<ProgramResponse>> getPrograms(
            @RequestParam(required = false) String language,
            @RequestParam(required = false) UUID topicId,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int limit) {

        log.info("Fetching catalog programs: language={}, topicId={}, page={}, limit={}",
                language, topicId, page, limit);

        Pageable pageable = PageRequest.of(page, Math.min(limit, 100));
        Page<Program> programs = programRepository.findPublishedWithPublishedLessons(
                language, topicId, pageable);

        Page<ProgramResponse> response = programs.map(this::toProgramResponse);

        return ResponseEntity.ok()
                .cacheControl(CacheControl.maxAge(5, TimeUnit.MINUTES).cachePublic())
                .body(response);
    }

    @GetMapping("/programs/{id}")
    public ResponseEntity<ProgramResponse> getProgram(@PathVariable UUID id) {
        log.info("Fetching catalog program: {}", id);

        return programRepository.findById(id)
                .filter(p -> p.getStatus() == Program.ProgramStatus.published)
                .map(this::toProgramResponse)
                .map(response -> ResponseEntity.ok()
                        .cacheControl(CacheControl.maxAge(5, TimeUnit.MINUTES).cachePublic())
                        .body(response))
                .orElse(ResponseEntity.notFound().build());
    }

    private ProgramResponse toProgramResponse(Program program) {
        return ProgramResponse.builder()
                .id(program.getId())
                .title(program.getTitle())
                .description(program.getDescription())
                .languagePrimary(program.getLanguagePrimary())
                .languagesAvailable(program.getLanguagesAvailable())
                .status(program.getStatus().name())
                .publishedAt(program.getPublishedAt())
                .build();
    }
}
