CREATE TABLE "daily_target_sheets" (
	"browser_id" uuid,
	"day" date,
	"targets" jsonb NOT NULL,
	"revision" integer NOT NULL,
	CONSTRAINT "daily_target_sheets_pkey" PRIMARY KEY("browser_id","day")
);
