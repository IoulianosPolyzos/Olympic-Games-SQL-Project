CREATE TABLE Athlete(
    Athlete_ID NUMBER(5) NOT NULL, -- Unique identifier for the athlete
    Athlete_NAME VARCHAR2(60) NOT NULL, -- The name of the athlete
    Athlete_SEX VARCHAR2(3) NULL CHECK(Athlete_SEX IN ('M.','F.')), -- The gender of the athlete, checked to be either "Male" or "Female"
    Athlete_DATE_OF_BIRTH DATE, -- The date of birth of the athlete
    Athlete_HAS_TEAM CHAR(3) NOT NULL CHECK (LENGTH(Athlete_HAS_TEAM) = 3), -- Team code the athlete belongs to, checked to be only 3 characters
    CONSTRAINT p_athl PRIMARY KEY (Athlete_ID) -- Primary key: Unique identifier number for each athlete
);

CREATE TABLE Country(
    Country_NOC_ID CHAR(3) NOT NULL CHECK (LENGTH(Country_NOC_ID) = 3), -- Unique identifier for the country's National Olympic Committee (NOC), checked to be only 3 characters
    Country_NAME VARCHAR2(30) NOT NULL, -- The name of the country
    CONSTRAINT p_country PRIMARY KEY (Country_NOC_ID) -- Primary key: Unique identifier for each country's NOC
);

CREATE TABLE Games(
    Games_Year INTEGER NOT NULL CONSTRAINT Games_check_four_digits CHECK (Games_Year >= 1896 AND Games_Year <= 2024), -- The year of the Olympic Games, constrained to be between 1896 and 2024
    Games_Period VARCHAR2(10) NULL CHECK(Games_Period IN ('winter','summer','WINTER','SUMMER','Winter','Summer')), -- The period of the Olympic Games, either "winter" or "summer"
    Games_City VARCHAR2(100) NOT NULL, -- The city where the Olympic Games took place
    Games_HostedInCountry CHAR(3) NOT NULL CHECK (LENGTH(Games_HostedInCountry) = 3), -- The country code where the Olympic Games were hosted, checked to be only 3 characters
    CONSTRAINT p_games PRIMARY KEY (Games_Year,Games_Period) -- Primary key: Combination of year and period uniquely identifies each Olympic Games
);

CREATE TABLE Participation(
    Participation_Athlete NUMBER(5) NOT NULL, -- The ID of the athlete participating
    Participation_Year INTEGER NOT NULL CONSTRAINT part_check_four_digits CHECK (Participation_Year >= 1896 AND Participation_Year <= 2024), -- The year of participation, constrained to be between 1896 and 2024
    Participation_Period VARCHAR2(10) NULL CHECK(Participation_Period IN ('winter','summer','WINTER','SUMMER','Winter','Summer')), -- The period of participation, either "winter" or "summer"
    Participation_Event VARCHAR(60) NOT NULL, -- The name of the event in which the athlete participated
    Participation_Medal VARCHAR2(7) CHECK (Participation_Medal IN ('-', 'bronze', 'gold', 'silver')), -- The type of medal won by the athlete or not
    CONSTRAINT p_participation PRIMARY KEY(Participation_Athlete,Participation_Year,Participation_Period,Participation_Event) -- Primary key: Combination of athlete ID, year, period, and event uniquely identifies each participation record
);

CREATE TABLE Event(
    Event_Ename VARCHAR(60) NOT NULL, -- The name of the event
    Event_Sport VARCHAR(20) NOT NULL, -- The sport associated with the event
    Event_Type VARCHAR(60) NOT NULL, -- The type or category of the event
    CONSTRAINT p_event PRIMARY KEY(Event_Ename) -- Primary key: Unique identifier for each event
);

-- Establishes a foreign key constraint in the ATHLETE table, linking Athlete_HAS_TEAM to Country_NOC_ID in the Country table.
ALTER TABLE ATHLETE
ADD CONSTRAINT fk_Country_Athlete FOREIGN KEY(Athlete_HAS_TEAM) REFERENCES Country(Country_NOC_ID);

-- Creates a foreign key constraint in the Participation table, connecting Participation_Athlete to Athlete_ID in the Athlete table.
ALTER TABLE Participation
ADD CONSTRAINT fk_Athlete_Participation FOREIGN KEY (Participation_Athlete) REFERENCES Athlete(Athlete_ID);

-- Defines a foreign key constraint in the Participation table, associating Participation_Year and Participation_Period with Games_Year and Games_Period in the Games table.
ALTER TABLE Participation
ADD CONSTRAINT fk_Games_Participation FOREIGN KEY (Participation_Year, Participation_Period) REFERENCES Games(Games_Year, Games_Period);

-- Establishes a foreign key constraint in the Participation table, linking Participation_Event to Event_Ename in the Event table.
ALTER TABLE Participation
ADD CONSTRAINT fk_Event_Participation FOREIGN KEY(Participation_Event) REFERENCES Event(Event_Ename);

-- Adds a foreign key constraint in the Games table, connecting Games_HostedInCountry to Country_NOC_ID in the Country table.
ALTER TABLE Games
ADD CONSTRAINT fk_Country_Games FOREIGN KEY (Games_HostedInCountry) REFERENCES Country(Country_NOC_ID);



--Α) Ποιοι αθλητές που συμμετέχουν στους φετινούς ΟΑ έχουν λάβει μετάλλιο σε προηγούμενη διοργάνωση, στο ίδιο αγώνισμα/άθλημα.
SELECT A.Athlete_NAME, A.Athlete_ID
FROM Athlete A
JOIN Participation P ON A.Athlete_ID = P.Participation_Athlete
WHERE P.Participation_Year = 2024 -- Filtering for the current Olympic Games year
AND A.Athlete_ID IN (
    -- Subquery to find athletes who have won a medal in previous editions in the same event/discipline
    SELECT Participation_Athlete
    FROM Participation
    WHERE Participation_Year < 2024 -- Filtering for previous Participations
    AND Participation_Medal != '-' -- Filtering for athletes who won a medal (excluding participation without a medal)
    AND Participation_Event = P.Participation_Event -- Ensure the same event/discipline
);


--B) Πόσοι αθλητές από κάθε χώρα συμμετέχουν στην πιο πρόσφατη διοργάνωση σε κάθε αγώνισμα
SELECT COUNT(p.Participation_Athlete) AS NUMBER_OF_ATHLETES, p.Participation_Event AS EVENT
FROM Participation p
JOIN Athlete a ON p.Participation_Athlete = a.Athlete_ID
WHERE p.Participation_Year = 2024 -- Filtering for the current Olympic Games year
AND p.Participation_Period = 'summer' -- Filtering for the summer period
GROUP BY p.Participation_Event; -- Grouping by event to count the number of athletes for each event


--Γ) Ποια αγωνίσματα έχουν εμφανιστεί σε λιγότερες από 2 ολυμπιάδες.
SELECT Participation_Event AS Event, COUNT(Participation_Event) AS Total_Count
FROM Participation
GROUP BY Participation_Event -- Grouping by event to count the occurrences of each event
HAVING COUNT(Participation_Event) < 2; -- Filtering for events that have appeared in less than 2 Olympic Games


--Δ) Ποια η χώρα με τα περισσότερα χρυσά μετάλλια μέχρι τώρα.
-- Create a view to calculate the count of gold medals for each country.
CREATE VIEW GoldMedalCounts AS (
    SELECT c.Country_NAME, COUNT(p.Participation_Medal) AS Gold_Medals
    FROM Participation p
    JOIN Athlete a ON p.Participation_Athlete = a.Athlete_ID
    JOIN Country c ON a.Athlete_HAS_TEAM = c.Country_NOC_ID
    WHERE p.Participation_Medal = 'gold' -- Filtering for gold medals
    GROUP BY c.Country_NAME -- Grouping by country to count gold medals per country
);

-- Select the country with the maximum number of gold medals from the view.
SELECT Country_NAME, Gold_Medals
FROM GoldMedalCounts
WHERE Gold_Medals = (
    SELECT MAX(Gold_Medals) FROM GoldMedalCounts -- Subquery to find the maximum count of gold medals
);


--Ε) Πόσες συμμετοχές στις ολυμπιάδες έχει πάρει ένας αθλητής της επιλογής σας (δώστε το ονοματεπώνυμο).
SELECT A.Athlete_NAME, COUNT(P.Participation_Athlete) AS Participation_Count
FROM Athlete A
JOIN Participation P ON A.Athlete_ID = P.Participation_Athlete
WHERE A.Athlete_NAME = 'Eleftherios Petrounias' -- Filtering for the specific athlete
GROUP BY A.Athlete_NAME; -- Grouping by athlete's name to count participations

