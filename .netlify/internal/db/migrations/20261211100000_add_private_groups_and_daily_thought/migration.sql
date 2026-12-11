ALTER TABLE duo_members DROP CONSTRAINT duo_members_pkey;
ALTER TABLE duo_members ADD PRIMARY KEY (user_id, space_id);

ALTER TABLE study_preferences ADD COLUMN active_space_id uuid REFERENCES duo_spaces(id) ON DELETE SET NULL;
UPDATE study_preferences AS pref SET active_space_id = member.space_id
FROM duo_members AS member WHERE member.user_id = pref.user_id;

ALTER TABLE duo_sessions ADD COLUMN deleted_at timestamptz;

