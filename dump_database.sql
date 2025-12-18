PROGETTO: EcoRail
STUDENTE: Alessandro Latorre
CORSO: Informatica per le Aziende Digitali (L-31)
DESCRIZIONE: Script di creazione DB, popolamento dati e query

1. CREAZIONE DATABASE E SELEZIONE

DROP DATABASE IF EXISTS EcoRailDB;
CREATE DATABASE EcoRailDB;
USE EcoRailDB;


2. CREAZIONE TABELLE (DDL)

CREATE TABLE Utenti (
    ID_Utente INT AUTO_INCREMENT PRIMARY KEY,
    Nome VARCHAR(50) NOT NULL,
    Cognome VARCHAR(50) NOT NULL,
    IndirizzoEmail VARCHAR(100) NOT NULL UNIQUE,
    PasswordHash VARCHAR(255) NOT NULL,
    DataRegistrazione TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Stazioni (
    ID_Stazione INT AUTO_INCREMENT PRIMARY KEY,
    NomeStazione VARCHAR(100) NOT NULL,
    Città VARCHAR(50) NOT NULL,
    BinariTotali INT DEFAULT 2
);

CREATE TABLE Treni (
    ID_Treno INT AUTO_INCREMENT PRIMARY KEY,
    CodiceTreno VARCHAR(10) NOT NULL UNIQUE,
    Modello VARCHAR(50),
    CapienzaMassima INT NOT NULL
);

CREATE TABLE Corse (
    ID_Corsa INT AUTO_INCREMENT PRIMARY KEY,
    FK_Treno INT NOT NULL,
    FK_StazionePartenza INT NOT NULL,
    FK_StazioneArrivo INT NOT NULL,
    DataOraPartenza DATETIME NOT NULL,
    DataOraArrivo DATETIME NOT NULL,
    PrezzoBase DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (FK_Treno) REFERENCES Treni(ID_Treno),
    FOREIGN KEY (FK_StazionePartenza) REFERENCES Stazioni(ID_Stazione),
    FOREIGN KEY (FK_StazioneArrivo) REFERENCES Stazioni(ID_Stazione),
    CHECK (DataOraPartenza < DataOraArrivo)
);

CREATE TABLE Biglietti (
    ID_Biglietto INT AUTO_INCREMENT PRIMARY KEY,
    CodiceUnivoco VARCHAR(20) NOT NULL UNIQUE,
    FK_Utente INT NOT NULL,
    FK_Corsa INT NOT NULL,
    DataAcquisto TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PrezzoFinale DECIMAL(10, 2) NOT NULL,
    Stato ENUM('VALIDO', 'ANNULLATO', 'USATO') DEFAULT 'VALIDO',
    FOREIGN KEY (FK_Utente) REFERENCES Utenti(ID_Utente),
    FOREIGN KEY (FK_Corsa) REFERENCES Corse(ID_Corsa)
);


3. CREAZIONE INDICI (PER PERFORMANCE)

CREATE INDEX idx_data_partenza ON Corse(DataOraPartenza);
CREATE INDEX idx_utente_biglietti ON Biglietti(FK_Utente);


4. POPOLAMENTO DATI (DML - ESEMPIO)

INSERT INTO Stazioni (NomeStazione, Città) VALUES 
('Roma Termini', 'Roma'),
('Milano Centrale', 'Milano'),
('Napoli Centrale', 'Napoli'),
('Firenze S.M.N.', 'Firenze');

INSERT INTO Treni (CodiceTreno, Modello, CapienzaMassima) VALUES 
('FR1000', 'Frecciarossa 1000', 450),
('IT500', 'Italo EVO', 400),
('IC700', 'Intercity Notte', 300);

INSERT INTO Utenti (Nome, Cognome, IndirizzoEmail, PasswordHash) VALUES 
('Mario', 'Rossi', 'mario.rossi@email.com', 'hash_password_1'),
('Luca', 'Bianchi', 'luca.bianchi@email.com', 'hash_password_2');

INSERT INTO Corse (FK_Treno, FK_StazionePartenza, FK_StazioneArrivo, DataOraPartenza, DataOraArrivo, PrezzoBase) VALUES 
(1, 1, 2, CONCAT(CURDATE(), ' 08:00:00'), CONCAT(CURDATE(), ' 11:00:00'), 89.90), -- Roma -> Milano oggi
(1, 2, 1, CONCAT(CURDATE(), ' 14:00:00'), CONCAT(CURDATE(), ' 17:00:00'), 89.90), -- Milano -> Roma oggi
(2, 3, 1, DATE_ADD(NOW(), INTERVAL 1 DAY), DATE_ADD(NOW(), INTERVAL 1 DAY), 45.50); -- Napoli -> Roma domani

INSERT INTO Biglietti (CodiceUnivoco, FK_Utente, FK_Corsa, PrezzoFinale, Stato) VALUES 
('PNR123XYZ', 1, 1, 89.90, 'VALIDO'),
('PNR456ABC', 2, 1, 65.00, 'VALIDO');


5. CODICE QUERY

-- QUERY A:

SELECT C.ID_Corsa, T.Modello, C.DataOraPartenza, C.DataOraArrivo, C.PrezzoBase
FROM Corse C
JOIN Stazioni P ON C.FK_StazionePartenza = P.ID_Stazione
JOIN Stazioni A ON C.FK_StazioneArrivo = A.ID_Stazione
JOIN Treni T ON C.FK_Treno = T.ID_Treno
WHERE P.Città = 'Roma' AND A.Città = 'Milano'
AND DATE(C.DataOraPartenza) = CURDATE();

-- QUERY B:

SELECT B.CodiceUnivoco, P.Città as Partenza, A.Città as Arrivo, C.DataOraPartenza, B.PrezzoFinale
FROM Biglietti B
JOIN Corse C ON B.FK_Corsa = C.ID_Corsa
JOIN Stazioni P ON C.FK_StazionePartenza = P.ID_Stazione
JOIN Stazioni A ON C.FK_StazioneArrivo = A.ID_Stazione
WHERE B.FK_Utente = 1;

-- QUERY C:

SELECT B.CodiceUnivoco, U.Cognome, B.Stato
FROM Biglietti B
JOIN Utenti U ON B.FK_Utente = U.ID_Utente
WHERE B.CodiceUnivoco = 'PNR123XYZ';

-- QUERY D:

SELECT C.ID_Corsa, P.Città as Da, A.Città as A, SUM(B.PrezzoFinale) as IncassoTotale
FROM Biglietti B
JOIN Corse C ON B.FK_Corsa = C.ID_Corsa
JOIN Stazioni P ON C.FK_StazionePartenza = P.ID_Stazione
JOIN Stazioni A ON C.FK_StazioneArrivo = A.ID_Stazione
GROUP BY C.ID_Corsa, P.Città, A.Città;

-- QUERY E:

SELECT T.CodiceTreno, P.NomeStazione, C.DataOraPartenza
FROM Corse C
JOIN Treni T ON C.FK_Treno = T.ID_Treno
JOIN Stazioni P ON C.FK_StazionePartenza = P.ID_Stazione
WHERE C.DataOraPartenza BETWEEN NOW() AND DATE_ADD(NOW(), INTERVAL 1 HOUR);

-- QUERY F:

SELECT C.ID_Corsa, T.Modello, T.CapienzaMassima, COUNT(B.ID_Biglietto) as PostiOccupati
FROM Corse C
JOIN Treni T ON C.FK_Treno = T.ID_Treno
JOIN Biglietti B ON B.FK_Corsa = C.ID_Corsa
WHERE B.Stato = 'VALIDO'
GROUP BY C.ID_Corsa, T.Modello, T.CapienzaMassima
HAVING PostiOccupati >= (T.CapienzaMassima * 0.90);

-- QUERY G:
SELECT U.Nome, U.Cognome, COUNT(B.ID_Biglietto) as ViaggiTotali, SUM(B.PrezzoFinale) as TotaleSpeso
FROM Utenti U
JOIN Biglietti B ON U.ID_Utente = B.FK_Utente
WHERE B.Stato = 'VALIDO'
GROUP BY U.ID_Utente, U.Nome, U.Cognome
ORDER BY TotaleSpeso DESC
LIMIT 10;