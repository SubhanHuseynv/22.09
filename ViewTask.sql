CREATE DATABASE VieWork
USE VieWork



CREATE TABLE Users( 
Id INT PRIMARY KEY IDENTITY,
Name VARCHAR(25) NOT NULL,
Surname VARCHAR(30) NOT NULL,
Username VARCHAR(75) NOT NULL UNIQUE,
Password VARCHAR(20) NOT NULL,
Gender VARCHAR(10) 
)


CREATE TABLE Artists(
Id INT PRIMARY KEY IDENTITY,
Name VARCHAR(25) NOT NULL,
Surname VARCHAR(30) NOT NULL,
FullName AS (Name + ' ' + Surname) UNIQUE,
Birthday DATE,
Gender VARCHAR(10)
)
--mence mugenni adi yada legebi(soyadi ile birlikde) unikal olmalidir

CREATE TABLE Categories(
Id INT PRIMARY KEY IDENTITY,
Name VARCHAR(25) NOT NULL UNIQUE
)


CREATE TABLE Musics(
Id INT PRIMARY KEY IDENTITY,
Name VARCHAR(100) NOT NULL,
Duration INT NOT NULL,
MusicArtist INT FOREIGN KEY REFERENCES Artists(Id),
MusicCategory INT FOREIGN KEY REFERENCES Categories(Id)
)


CREATE TABLE PlayLists(
UserId INT FOREIGN KEY REFERENCES Users(Id),
MusicId INT FOREIGN KEY REFERENCES Musics(Id)
PRIMARY KEY(UserId,MusicId)
)




CREATE VIEW MusicInfo 
AS 
SELECT m.Name AS MusicName,m.Duration, c.Name AS CategoryName, a.Name AS ArtistName FROM Musics m
JOIN Categories c
ON m.MusicCategory = c.Id
JOIN Artists a 
ON m.MusicArtist = a.Id


CREATE PROCEDURE usp_GetPlayListById @Id INT
AS
SELECT * FROM MusicInfo
JOIN PlayLists AS p
ON p.UserId=@Id



EXEC usp_GetPlayListById 3







CREATE PROCEDURE usp_CreateMusic @Name VARCHAR(100),@Duration INT,@CategoryID INT, @ArtistID INT
AS
BEGIN
    INSERT INTO Musics (Name, Duration, MusicCategory, MusicArtist)
    VALUES (@Name, @Duration, @CategoryID, @ArtistID)
END
GO


CREATE PROCEDURE usp_CreateUser @Name VARCHAR(25),@Surname VARCHAR(30), @Username VARCHAR(75),@Password VARCHAR(20), @Gender VARCHAR(10)
AS
BEGIN
    INSERT INTO Users (Name, Surname, Username, Password, Gender)
    VALUES (@Name, @Surname, @Username, @Password, @Gender)
END
GO


CREATE PROCEDURE usp_CreateCategory
    @Name VARCHAR(25)
AS
BEGIN
    INSERT INTO Categories (Name)
    VALUES (@Name)
END
GO





CREATE FUNCTION GetArtistsCount(@UserID INT)
RETURNS INT
AS
BEGIN
    DECLARE @Count INT

    SELECT @Count = COUNT(a.ID)
    FROM PlayLists p
    JOIN Musics m 
    ON p.MusicID = m.ID
    JOIN Artists a 
    ON m.ID = a.ID
    WHERE p.UserId = @UserID;

    RETURN @Count
END


ALTER TABLE Users
ADD IsDeleted BIT 

CREATE TRIGGER SoftDelete
ON Users
INSTEAD OF DELETE
AS
BEGIN

DECLARE @isDeleted BIT
DECLARE @id INT

SELECT @isDeleted=IsDeleted,@id=Id FROM DELETED

IF(@isDeleted=0 OR @isDeleted IS NULL)
	BEGIN
	 UPDATE Users SET IsDeleted=1 WHERE Id=@id
	END
ELSE
	BEGIN
	DELETE FROM Users WHERE Id=@id
	END

END





















SELECT ID, Name, Duration FROM Musics
ORDER BY Duration DESC



