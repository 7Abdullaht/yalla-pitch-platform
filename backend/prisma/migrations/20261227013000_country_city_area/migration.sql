-- PROF-02: replace administrative grouping with operational country/city/area.
-- Preflight: reject ambiguous legacy city names before changing persistent tables.
-- A duplicate across governorates needs a deliberate rename/merge decision.
CREATE TEMPORARY TABLE `_city_name_preflight` (
    `nameAr` VARCHAR(191) NOT NULL UNIQUE
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
INSERT INTO `_city_name_preflight` (`nameAr`) SELECT `nameAr` FROM `City`;
DROP TEMPORARY TABLE `_city_name_preflight`;

-- CreateTable
CREATE TABLE `Country` (
    `id` INTEGER NOT NULL AUTO_INCREMENT,
    `code` CHAR(2) NOT NULL,
    `nameAr` VARCHAR(191) NOT NULL,
    `nameEn` VARCHAR(191) NOT NULL,
    UNIQUE INDEX `Country_code_key`(`code`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- Expand: keep existing city identifiers, names and activation state.
ALTER TABLE `City` ADD COLUMN `countryId` INTEGER NULL;

-- Only backfill Yemen if legacy city rows exist. Fresh databases stay empty until seeding.
INSERT INTO `Country` (`code`, `nameAr`, `nameEn`)
SELECT 'YE', 'اليمن', 'Yemen' FROM DUAL WHERE EXISTS (SELECT 1 FROM `City`);

UPDATE `City` SET `countryId` = (SELECT `id` FROM `Country` WHERE `code` = 'YE`);
ALTER TABLE `City` MODIFY COLUMN `countryId` INTEGER NOT NULL;
CREATE UNIQUE INDEX `City_countryId_nameAr_key` ON `City`(`countryId`, `nameAr`);
ALTER TABLE `City` ADD CONSTRAINT `City_countryId_fkey` FOREIGN KEY (`countryId`) REFERENCES `Country`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- Contract: remove the superseded administrative grouping.
ALTER TABLE `City` DROP FOREIGN KEY `City_governorateId_fkey`;
DROP INDEX `City_governorateId_nameAr_key` ON `City`;
ALTER TABLE `City` DROP COLUMN `governorateId`;
DROP TABLE `Governorate`;

-- CreateTable
CREATE TABLE `Area` (
    `id` INTEGER NOT NULL AUTO_INCREMENT,
    `nameAr` VARCHAR(191) NOT NULL,
    `nameEn` VARCHAR(191) NOT NULL,
    `isActive` BOOLEAN NOT NULL DEFAULT false,
    `cityId` INTEGER NOT NULL,
    UNIQUE INDEX `Area_cityId_nameAr_key`(`cityId`, `nameAr`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

ALTER TABLE `Area` ADD CONSTRAINT `Area_cityId_fkey` FOREIGN KEY (`cityId`) REFERENCES `City`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;
