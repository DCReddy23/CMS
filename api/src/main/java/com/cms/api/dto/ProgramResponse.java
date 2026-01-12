package com.cms.api.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;
import java.util.UUID;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ProgramResponse {
    private UUID id;
    private String title;
    private String description;
    private String languagePrimary;
    private String[] languagesAvailable;
    private String status;
    private LocalDateTime publishedAt;
}
