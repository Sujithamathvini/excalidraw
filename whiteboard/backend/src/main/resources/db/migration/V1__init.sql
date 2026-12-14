-- V1: first schema for the whiteboard app.
-- Flyway runs this once, records it in flyway_schema_history, and never runs it again.
-- To change the schema later, add V2__something.sql instead of editing this file.

CREATE TABLE users (
    id            UUID         PRIMARY KEY DEFAULT gen_random_uuid(),
    email         VARCHAR(255) NOT NULL UNIQUE,
    name          VARCHAR(100) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    created_at    TIMESTAMPTZ  NOT NULL DEFAULT now()
);

-- Folders form a tree: parent_id points to another folder, NULL means "at the root".
CREATE TABLE folders (
    id         UUID         PRIMARY KEY DEFAULT gen_random_uuid(),
    owner_id   UUID         NOT NULL REFERENCES users (id),
    parent_id  UUID         REFERENCES folders (id),
    name       VARCHAR(255) NOT NULL,
    created_at TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ  NOT NULL DEFAULT now(),
    deleted_at TIMESTAMPTZ  -- soft delete: set this instead of deleting, gives you a Trash
);

CREATE INDEX idx_folders_owner_parent
    ON folders (owner_id, parent_id)
    WHERE deleted_at IS NULL;

-- Board metadata only. The drawing itself lives in board_scenes,
-- so listing a folder never loads large JSON.
CREATE TABLE boards (
    id            UUID         PRIMARY KEY DEFAULT gen_random_uuid(),
    owner_id      UUID         NOT NULL REFERENCES users (id),
    folder_id     UUID         REFERENCES folders (id),
    title         VARCHAR(255) NOT NULL DEFAULT 'Untitled',
    thumbnail_key VARCHAR(512),
    created_at    TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at    TIMESTAMPTZ  NOT NULL DEFAULT now(),
    deleted_at    TIMESTAMPTZ
);

CREATE INDEX idx_boards_owner_folder
    ON boards (owner_id, folder_id)
    WHERE deleted_at IS NULL;

-- The drawing: an array of elements (rectangles, arrows, text...) stored as JSONB.
-- version is used for optimistic locking when autosaving.
CREATE TABLE board_scenes (
    board_id   UUID        PRIMARY KEY REFERENCES boards (id) ON DELETE CASCADE,
    elements   JSONB       NOT NULL DEFAULT '[]'::jsonb,
    app_state  JSONB       NOT NULL DEFAULT '{}'::jsonb,
    version    BIGINT      NOT NULL DEFAULT 0,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
