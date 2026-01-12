package com.cms.worker.service;

import com.cms.worker.entity.Lesson;
import com.cms.worker.entity.Program;
import com.cms.worker.repository.LessonRepository;
import com.cms.worker.repository.ProgramRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;
import java.util.UUID;

@Service
@Slf4j
@RequiredArgsConstructor
public class PublisherWorker {

    private final LessonRepository lessonRepository;
    private final ProgramRepository programRepository;

    /**
     * Runs every minute to publish scheduled lessons.
     * This is idempotent and concurrency-safe using database row-level locking.
     */
    @Scheduled(cron = "${scheduler.publish.cron}")
    @Transactional
    public void publishScheduledLessons() {
        LocalDateTime now = LocalDateTime.now();
        log.info("Starting scheduled publish check at {}", now);

        try {
            // Find lessons ready to be published with FOR UPDATE lock for concurrency safety
            List<Lesson> lessonsToPublish = lessonRepository.findScheduledLessonsReadyToPublishWithLock(now);

            if (lessonsToPublish.isEmpty()) {
                log.info("No lessons ready to publish");
                return;
            }

            log.info("Found {} lessons ready to publish", lessonsToPublish.size());

            for (Lesson lesson : lessonsToPublish) {
                publishLesson(lesson, now);
            }

            log.info("Successfully published {} lessons", lessonsToPublish.size());

        } catch (Exception e) {
            log.error("Error during scheduled publish", e);
            throw e; // Re-throw to trigger transaction rollback
        }
    }

    private void publishLesson(Lesson lesson, LocalDateTime publishTime) {
        log.info("Publishing lesson {} - {}", lesson.getId(), lesson.getTitle());

        // Update lesson status
        lesson.setStatus(Lesson.LessonStatus.published);
        
        // Set published_at only if it's not already set (idempotent)
        if (lesson.getPublishedAt() == null) {
            lesson.setPublishedAt(publishTime);
        }

        lessonRepository.save(lesson);

        // Check and update program status if needed
        updateProgramStatus(lesson.getTerm().getProgram().getId());

        log.info("Successfully published lesson {}", lesson.getId());
    }

    private void updateProgramStatus(UUID programId) {
        Program program = programRepository.findById(programId)
                .orElseThrow(() -> new RuntimeException("Program not found: " + programId));

        // If program is not published yet, check if it has at least one published lesson
        if (program.getStatus() != Program.ProgramStatus.published) {
            List<Lesson> publishedLessons = lessonRepository.findPublishedByProgramId(programId);

            if (!publishedLessons.isEmpty()) {
                log.info("Program {} has published lessons, updating status to published", programId);
                program.setStatus(Program.ProgramStatus.published);

                // Set published_at only once (first publish)
                if (program.getPublishedAt() == null) {
                    program.setPublishedAt(LocalDateTime.now());
                }

                programRepository.save(program);
                log.info("Program {} status updated to published", programId);
            }
        }
    }
}
