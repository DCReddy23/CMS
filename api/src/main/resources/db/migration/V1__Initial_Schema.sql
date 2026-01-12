-- Initial CMS Schema with all constraints and indexes

-- Create ENUM types (PostgreSQL)
CREATE TYPE program_status AS ENUM ('draft', 'published', 'archived');
CREATE TYPE lesson_status AS ENUM ('draft', 'scheduled', 'published', 'archived');
CREATE TYPE content_type AS ENUM ('video', 'article');
CREATE TYPE asset_variant AS ENUM ('portrait', 'landscape', 'square', 'banner');
CREATE TYPE asset_type AS ENUM ('poster', 'thumbnail');
CREATE TYPE user_role AS ENUM ('admin', 'editor', 'viewer');

-- Users table
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role user_role NOT NULL DEFAULT 'viewer',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Topics table
CREATE TABLE topics (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(255) NOT NULL UNIQUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Programs table
CREATE TABLE programs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title VARCHAR(500) NOT NULL,
    description TEXT,
    language_primary VARCHAR(10) NOT NULL,
    languages_available TEXT[] NOT NULL,
    status program_status NOT NULL DEFAULT 'draft',
    published_at TIMESTAMP,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT check_primary_in_available CHECK (language_primary = ANY(languages_available))
);

-- Program-Topic many-to-many
CREATE TABLE program_topics (
    program_id UUID NOT NULL REFERENCES programs(id) ON DELETE CASCADE,
    topic_id UUID NOT NULL REFERENCES topics(id) ON DELETE CASCADE,
    PRIMARY KEY (program_id, topic_id)
);

-- Program assets
CREATE TABLE program_assets (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    program_id UUID NOT NULL REFERENCES programs(id) ON DELETE CASCADE,
    language VARCHAR(10) NOT NULL,
    variant asset_variant NOT NULL,
    asset_type asset_type NOT NULL,
    url TEXT NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT unique_program_asset UNIQUE (program_id, language, variant, asset_type)
);

-- Terms table
CREATE TABLE terms (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    program_id UUID NOT NULL REFERENCES programs(id) ON DELETE CASCADE,
    term_number INTEGER NOT NULL,
    title VARCHAR(500),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT unique_term_per_program UNIQUE (program_id, term_number),
    CONSTRAINT check_term_number_positive CHECK (term_number > 0)
);

-- Lessons table
CREATE TABLE lessons (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    term_id UUID NOT NULL REFERENCES terms(id) ON DELETE CASCADE,
    lesson_number INTEGER NOT NULL,
    title VARCHAR(500) NOT NULL,
    content_type content_type NOT NULL,
    duration_ms INTEGER,
    is_paid BOOLEAN NOT NULL DEFAULT FALSE,
    
    content_language_primary VARCHAR(10) NOT NULL,
    content_languages_available TEXT[] NOT NULL,
    content_urls_by_language JSONB NOT NULL,
    
    subtitle_languages TEXT[],
    subtitle_urls_by_language JSONB,
    
    status lesson_status NOT NULL DEFAULT 'draft',
    publish_at TIMESTAMP,
    published_at TIMESTAMP,
    
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT unique_lesson_per_term UNIQUE (term_id, lesson_number),
    CONSTRAINT check_lesson_number_positive CHECK (lesson_number > 0),
    CONSTRAINT check_primary_content_in_available CHECK (content_language_primary = ANY(content_languages_available)),
    CONSTRAINT check_duration_if_video CHECK (content_type != 'video' OR duration_ms IS NOT NULL),
    CONSTRAINT check_scheduled_has_publish_at CHECK (status != 'scheduled' OR publish_at IS NOT NULL),
    CONSTRAINT check_published_has_published_at CHECK (status != 'published' OR published_at IS NOT NULL)
);

-- Lesson assets
CREATE TABLE lesson_assets (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    lesson_id UUID NOT NULL REFERENCES lessons(id) ON DELETE CASCADE,
    language VARCHAR(10) NOT NULL,
    variant asset_variant NOT NULL,
    asset_type asset_type NOT NULL,
    url TEXT NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT unique_lesson_asset UNIQUE (lesson_id, language, variant, asset_type)
);

-- Create indexes for performance

-- Programs indexes
CREATE INDEX idx_programs_status ON programs(status);
CREATE INDEX idx_programs_language_primary ON programs(language_primary);
CREATE INDEX idx_programs_published_at ON programs(published_at DESC NULLS LAST);
CREATE INDEX idx_programs_status_language_published ON programs(status, language_primary, published_at);

-- Program Topics indexes
CREATE INDEX idx_program_topics_topic_id ON program_topics(topic_id);
CREATE INDEX idx_program_topics_program_id ON program_topics(program_id);

-- Program Assets indexes
CREATE INDEX idx_program_assets_program_id ON program_assets(program_id);
CREATE INDEX idx_program_assets_lookup ON program_assets(program_id, language, asset_type);

-- Terms indexes
CREATE INDEX idx_terms_program_id ON terms(program_id);

-- Lessons indexes
CREATE INDEX idx_lessons_term_id ON lessons(term_id);
CREATE INDEX idx_lessons_lesson_number ON lessons(term_id, lesson_number);
CREATE INDEX idx_lessons_status_publish_at ON lessons(status, publish_at) WHERE status = 'scheduled';
CREATE INDEX idx_lessons_status ON lessons(status);
CREATE INDEX idx_lessons_published_at ON lessons(published_at DESC NULLS LAST);

-- Lesson Assets indexes
CREATE INDEX idx_lesson_assets_lesson_id ON lesson_assets(lesson_id);
CREATE INDEX idx_lesson_assets_lookup ON lesson_assets(lesson_id, language, asset_type);

-- Users indexes
CREATE INDEX idx_users_email ON users(email);

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Triggers for updated_at
CREATE TRIGGER update_programs_updated_at BEFORE UPDATE ON programs
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_lessons_updated_at BEFORE UPDATE ON lessons
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
