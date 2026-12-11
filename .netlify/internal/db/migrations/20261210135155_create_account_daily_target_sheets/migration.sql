CREATE TABLE "account_daily_target_sheets" (
	"user_id" text,
	"day" date,
	"targets" jsonb NOT NULL,
	"revision" integer NOT NULL,
	CONSTRAINT "account_daily_target_sheets_pkey" PRIMARY KEY("user_id","day")
);
