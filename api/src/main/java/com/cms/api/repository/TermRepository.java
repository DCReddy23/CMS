package com.cms.api.repository;

import com.cms.api.entity.Term;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.UUID;

@Repository
public interface TermRepository extends JpaRepository<Term, UUID> {
    List<Term> findByProgramIdOrderByTermNumberAsc(UUID programId);
}
