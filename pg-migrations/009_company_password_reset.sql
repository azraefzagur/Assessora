CREATE TABLE password_reset_tokens (
  id uuid PRIMARY KEY,
  user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  token_hash char(64) NOT NULL UNIQUE,
  expires_at timestamptz NOT NULL,
  consumed_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX password_reset_tokens_user_idx ON password_reset_tokens (user_id, created_at DESC);

CREATE TABLE password_reset_requests (
  id uuid PRIMARY KEY,
  email_hash char(64) NOT NULL,
  ip_hash char(64) NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX password_reset_requests_email_idx ON password_reset_requests (email_hash, created_at);
CREATE INDEX password_reset_requests_ip_idx ON password_reset_requests (ip_hash, created_at);

ALTER TABLE email_jobs ADD COLUMN password_reset_id uuid UNIQUE REFERENCES password_reset_tokens(id);
ALTER TABLE email_jobs DROP CONSTRAINT email_jobs_kind_check;
ALTER TABLE email_jobs ADD CONSTRAINT email_jobs_kind_check
  CHECK (kind IN ('login_code','invitation','password_reset'));
ALTER TABLE email_jobs DROP CONSTRAINT email_jobs_check;
ALTER TABLE email_jobs ADD CONSTRAINT email_jobs_payload_check CHECK (
  (kind='login_code' AND login_code_id IS NOT NULL AND invitation_id IS NULL AND password_reset_id IS NULL)
  OR (kind='invitation' AND invitation_id IS NOT NULL AND login_code_id IS NULL AND password_reset_id IS NULL)
  OR (kind='password_reset' AND password_reset_id IS NOT NULL AND login_code_id IS NULL AND invitation_id IS NULL)
);
