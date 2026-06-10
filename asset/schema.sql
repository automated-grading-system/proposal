CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

CREATE TYPE role AS ENUM (
    'student',
    'lecturer',
    'admin'
);

CREATE TABLE accounts (
    id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
    full_name varchar(120) NOT NULL,
    email varchar(255) NOT NULL UNIQUE,
    password text NOT NULL,
    role role NOT NULL,
    is_locked bool NOT NULL DEFAULT false,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE classes (
    id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
    name varchar(150) NOT NULL,
    description text,
    created_by uuid NOT NULL REFERENCES accounts(id),
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE class_students (
    id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
    class_id uuid NOT NULL REFERENCES classes(id),
    student_id uuid NOT NULL REFERENCES accounts(id),
    joined_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (class_id, student_id)
);

CREATE TABLE labs (
    id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
    class_id uuid NOT NULL REFERENCES classes(id) ON DELETE CASCADE,
    title text NOT NULL,
    detail_path text NOT NULL,
    collection_path text NOT NULL,
    deadline timestamptz NOT NULL,
    created_by uuid NOT NULL REFERENCES accounts(id) ON DELETE RESTRICT,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TYPE submission_status AS ENUM (
    'pending',
    'running',
    'passed',
    'failed'
);

CREATE TABLE submissions (
    id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
    lab_id uuid NOT NULL REFERENCES labs(id) ON DELETE CASCADE,
    student_id uuid NOT NULL REFERENCES accounts(id) ON DELETE RESTRICT,
    source_code_path text NOT NULL,
    submitted_at timestamptz NOT NULL DEFAULT now(),
    status submission_status NOT NULL DEFAULT 'pending'::submission_status
);

CREATE TABLE IF NOT EXISTS evaluation_details (
    id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
    submission_id uuid NOT NULL REFERENCES submissions(id) ON DELETE CASCADE,
    criteria text NOT NULL,
    is_passed bool NOT NULL
);
