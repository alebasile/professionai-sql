-- DATABASE DI PARTENZA
USE banca;

-- DEFINIZIONE NUOVA TABELLA DA CREARE
CREATE TABLE cliente_features (
    id_cliente INT, eta INT,
    tot_conti INT, conto_base INT, conto_business INT, conto_privati INT, conto_famiglie INT,
    tot_transazioni_entrata INT, tot_importo_entrata DECIMAL(10, 2),
    importo_entrate_conto_base DECIMAL(10,2), importo_entrate_conto_business DECIMAL(10,2), importo_entrate_conto_prinvati DECIMAL(10,2), importo_entrate_conto_famiglie DECIMAL(10,2),
    transazioni_stipendio INT, transazioni_pensione INT, transazioni_dividendi INT, 
	tot_transazioni_uscita INT, tot_importo_uscita DECIMAL(10, 2),
    importo_uscite_conto_base DECIMAL(10,2), importo_uscite_conto_business DECIMAL(10,2), importo_uscite_conto_prinvati DECIMAL(10,2), importo_uscite_conto_famiglie DECIMAL(10,2),
    transazioni_online INT, transazioni_mutuo INT,  transazioni_hotel INT,  transazioni_aereo INT,  transazioni_spesa INT
); 

-- NUMERO TOTALE DI CONTI POSSEDUTI E CONTEGGIO PER TIPOLOGIA
CREATE OR REPLACE VIEW conti AS
SELECT cliente.id_cliente,
	-- NUMERO TOTALE DI CONTI POSSEDUTI
    COUNT(conto.id_conto) AS tot_conti,
    -- NUMERO DI CONTI POSSEDUTI PER TIPOLOGIA
    SUM(CASE WHEN conto.id_tipo_conto = 0 THEN 1 ELSE 0 END) AS conto_base,
    SUM(CASE WHEN conto.id_tipo_conto = 1 THEN 1 ELSE 0 END) AS conto_business,
    SUM(CASE WHEN conto.id_tipo_conto = 2 THEN 1 ELSE 0 END) AS conto_privati,
    SUM(CASE WHEN conto.id_tipo_conto = 3 THEN 1 ELSE 0 END) AS conto_famiglie
FROM cliente INNER JOIN 
	 conto ON cliente.id_cliente = conto.id_cliente
GROUP BY cliente.id_cliente;
    
-- NUMERO TOTALE DI TRANSAZIONI IN ENTRATA E CONTEGGIO PER TIPOLOGIA CON RELATIVO IMPORTO TRANSATO
CREATE OR REPLACE VIEW entrate AS
SELECT cliente.id_cliente,
    -- NUMERO DI TRANSAZIONI IN ENTRATA SU TUTTI I CONTI
	COUNT(segno) AS tot_transazioni_entrata,
    -- IMPORTO TRANSATO IN ENTRATA SU TUTTI I CONTI
    SUM(importo) AS tot_importo_entrata,
    -- NUMERO DI TRANSAZIONI IN ENTRATA PER TIPOLOGIA
    SUM(CASE WHEN transazioni.id_tipo_trans = 0 THEN 1 ELSE 0 END) AS transazioni_stipendio,
	SUM(CASE WHEN transazioni.id_tipo_trans = 1 THEN 1 ELSE 0 END) AS transazioni_pensione,
	SUM(CASE WHEN transazioni.id_tipo_trans = 2 THEN 1 ELSE 0 END) AS transazioni_dividendi,
    -- IMPORTO TRANSATO IN ENTRATA PER TIPOLOGIA DI CONTO
	SUM(CASE WHEN conto.id_tipo_conto = 0 THEN importo ELSE 0 END) AS importo_entrate_conto_base,
    SUM(CASE WHEN conto.id_tipo_conto = 1 THEN importo ELSE 0 END) AS importo_entrate_conto_business,
    SUM(CASE WHEN conto.id_tipo_conto = 2 THEN importo ELSE 0 END) AS importo_entrate_conto_privati,
    SUM(CASE WHEN conto.id_tipo_conto = 3 THEN importo ELSE 0 END) AS importo_entrate_conto_famiglie
FROM cliente INNER JOIN 
	 conto ON cliente.id_cliente = conto.id_cliente INNER JOIN 
     transazioni ON conto.id_conto = transazioni.id_conto INNER JOIN 
     tipo_transazione ON transazioni.id_tipo_trans = tipo_transazione.id_tipo_transazione
WHERE segno = "+"
GROUP BY cliente.id_cliente;

-- NUMERO TOTALE DI TRANSAZIONI IN USCITA E CONTEGGIO PER TIPOLOGIA CON RELATIVO IMPORTO TRANSATO
CREATE OR REPLACE VIEW uscite AS
SELECT cliente.id_cliente,
	-- NUMERO DI TRANSAZIONI IN USCITA SU TUTTI I CONTI
    COUNT(segno) AS tot_transazioni_uscita,
    -- IMPORTO TRANSATO IN USCITA SU TUTTI I CONTI
    SUM(importo) AS tot_importo_uscita,
    -- NUMERO DI TRANSAZIONI IN USCITA PER TIPOLOGIA
    SUM(CASE WHEN transazioni.id_tipo_trans = 3 THEN 1 ELSE 0 END) AS transazioni_online,
	SUM(CASE WHEN transazioni.id_tipo_trans = 4 THEN 1 ELSE 0 END) AS transazioni_mutuo,
	SUM(CASE WHEN transazioni.id_tipo_trans = 5 THEN 1 ELSE 0 END) AS transazioni_hotel,
	SUM(CASE WHEN transazioni.id_tipo_trans = 6 THEN 1 ELSE 0 END) AS transazioni_aereo,
	SUM(CASE WHEN transazioni.id_tipo_trans = 7 THEN 1 ELSE 0 END) AS transazioni_spesa,
    -- IMPORTO TRANSATO IN USCITA PER TIPOLOGIA DI CONTO
    SUM(CASE WHEN conto.id_tipo_conto = 0 THEN importo ELSE 0 END) AS importo_uscite_conto_base,
    SUM(CASE WHEN conto.id_tipo_conto = 1 THEN importo ELSE 0 END) AS importo_uscite_conto_business,
    SUM(CASE WHEN conto.id_tipo_conto = 2 THEN importo ELSE 0 END) AS importo_uscite_conto_privati,
    SUM(CASE WHEN conto.id_tipo_conto = 3 THEN importo ELSE 0 END) AS importo_uscite_conto_famiglie
FROM cliente INNER JOIN 
	 conto ON cliente.id_cliente = conto.id_cliente INNER JOIN 
     transazioni ON conto.id_conto = transazioni.id_conto INNER JOIN 
     tipo_transazione ON transazioni.id_tipo_trans = tipo_transazione.id_tipo_transazione
WHERE segno = "-"
GROUP BY cliente.id_cliente;

-- SVUOTAMENTO TABELLA
TRUNCATE TABLE cliente_features;
-- COMPLETAMENTO TABELLA
INSERT INTO cliente_features
SELECT cliente.id_cliente, 
	-- ETA
	TIMESTAMPDIFF(YEAR,data_nascita,CURRENT_DATE()) AS eta, 
	-- NUMERO TOTALE DI CONTI POSSEDUTI
    IFNULL(conti.tot_conti, 0) AS tot_conti,
    -- NUMERO DI CONTI POSSEDUTI PER TIPOLOGIA
	IFNULL(conti.conto_base, 0) AS conto_base, 
    IFNULL(conti.conto_business, 0) AS conto_business, 
    IFNULL(conti.conto_privati, 0) AS conto_privati, 
    IFNULL(conti.conto_famiglie, 0) AS conto_famiglie,
    -- NUMERO DI TRANSAZIONI IN ENTRATA SU TUTTI I CONTI
    IFNULL(entrate.tot_transazioni_entrata, 0) AS tot_transazioni_entrata,
    -- IMPORTO TRANSATO IN ENTRATA SU TUTTI I CONTI
    IFNULL(entrate.tot_importo_entrata, 0) AS tot_importo_entrata,
	-- IMPORTO TRANSATO IN ENTRATA PER TIPOLOGIA DI CONTO
    IFNULL(entrate.importo_entrate_conto_base, 0) AS importo_entrate_conto_base,
    IFNULL(entrate.importo_entrate_conto_business, 0) AS importo_entrate_conto_business,
    IFNULL(entrate.importo_entrate_conto_privati, 0) AS importo_entrate_conto_privati,
    IFNULL(entrate.importo_entrate_conto_famiglie, 0) AS importo_entrate_conto_famiglie,
	-- NUMERO DI TRANSAZIONI IN ENTRATA PER TIPOLOGIA
    IFNULL(entrate.transazioni_stipendio, 0) AS transazioni_stipendio,
    IFNULL(entrate.transazioni_pensione, 0) AS transazioni_pensione,
    IFNULL(entrate.transazioni_dividendi, 0) AS transazioni_dividendi,
	-- NUMERO DI TRANSAZIONI IN USCITA SU TUTTI I CONTI
    IFNULL(uscite.tot_transazioni_uscita, 0) AS tot_transazioni_uscita,
    -- IMPORTO TRANSATO IN USCITA SU TUTTI I CONTI
    IFNULL(uscite.tot_importo_uscita, 0) AS tot_importo_uscita,
	-- IMPORTO TRANSATO IN USCITA PER TIPOLOGIA DI CONTO
	IFNULL(uscite.importo_uscite_conto_base, 0) AS importo_uscite_conto_base,
	IFNULL(uscite.importo_uscite_conto_business, 0) AS importo_uscite_conto_business,
	IFNULL(uscite.importo_uscite_conto_privati, 0) AS importo_uscite_conto_privati,
	IFNULL(uscite.importo_uscite_conto_famiglie, 0) AS importo_uscite_conto_famiglie,
	-- NUMERO DI TRANSAZIONI IN USCITA PER TIPOLOGIA
    IFNULL(uscite.transazioni_online, 0) AS transazioni_online,
    IFNULL(uscite.transazioni_mutuo, 0) AS transazioni_mutuo,
    IFNULL(uscite.transazioni_hotel, 0) AS transazioni_hotel,
    IFNULL(uscite.transazioni_aereo, 0) AS transazioni_aereo,
    IFNULL(uscite.transazioni_spesa, 0) AS transazioni_spesa
FROM cliente LEFT JOIN
	 conti on cliente.id_cliente=conti.id_cliente LEFT JOIN
     entrate on cliente.id_cliente=entrate.id_cliente LEFT JOIN
     uscite on cliente.id_cliente=uscite.id_cliente;

SELECT *
FROM cliente_features;