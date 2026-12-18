--liquibase formatted sql

--changeset padel365:1-table-terrains
--comment Les terrains d'un club, pour la future réservation en ligne
CREATE TABLE terrains (
    id    BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    club  VARCHAR(80) NOT NULL,
    nom   VARCHAR(40) NOT NULL
);
--rollback DROP TABLE terrains;

--changeset padel365:2-terrain-couvert
--comment Les joueurs veulent savoir s'ils joueront sous la pluie
ALTER TABLE terrains ADD COLUMN couvert BOOLEAN NOT NULL DEFAULT false;
--rollback ALTER TABLE terrains DROP COLUMN couvert;
