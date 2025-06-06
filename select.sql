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

