USE SONEDE_DW;
GO

IF OBJECT_ID('dbo.Fact_Abonnes', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Fact_Abonnes (
        Abonne_Fact_SK INT IDENTITY(1,1) PRIMARY KEY,
        Temps_SK INT NOT NULL,
        Territoire_SK INT NOT NULL,
        Usage_SK INT NOT NULL,
        Nb_Abonnes INT NOT NULL,

        FOREIGN KEY (Temps_SK)
            REFERENCES dbo.Dim_Temps(Temps_SK),

        FOREIGN KEY (Territoire_SK)
            REFERENCES dbo.Dim_Territoire(Territoire_SK),

        FOREIGN KEY (Usage_SK)
            REFERENCES dbo.Dim_Usage(Usage_SK),

        CONSTRAINT UQ_Fact_Abonnes_Grain
            UNIQUE (Temps_SK, Territoire_SK, Usage_SK)
    );
END;
GO