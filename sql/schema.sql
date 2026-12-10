DROP DATABASE IF EXISTS solar_plant_db;
CREATE DATABASE solar_plant_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE solar_plant_db;


CREATE TABLE Users (
    National_ID CHAR(10) NOT NULL,
    Username    VARCHAR(50) NOT NULL,
    First_Name  VARCHAR(50) NOT NULL,
    Last_Name   VARCHAR(50) NOT NULL,
    CONSTRAINT pk_users PRIMARY KEY (National_ID),
    CONSTRAINT uq_users_username UNIQUE (Username)
) ENGINE=InnoDB;

CREATE TABLE User_Phones (
    National_ID  CHAR(10) NOT NULL,
    Phone_Number VARCHAR(20) NOT NULL,
    CONSTRAINT pk_user_phones PRIMARY KEY (National_ID, Phone_Number),
    CONSTRAINT fk_user_phones_user
        FOREIGN KEY (National_ID) REFERENCES Users(National_ID)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Admins (
    National_ID     CHAR(10) NOT NULL,
    Seniority_Level VARCHAR(30) NOT NULL,
    CONSTRAINT pk_admins PRIMARY KEY (National_ID),
    CONSTRAINT fk_admins_user
        FOREIGN KEY (National_ID) REFERENCES Users(National_ID)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Experts (
    National_ID        CHAR(10) NOT NULL,
    Field_of_Expertise VARCHAR(100) NOT NULL,
    CONSTRAINT pk_experts PRIMARY KEY (National_ID),
    CONSTRAINT fk_experts_user
        FOREIGN KEY (National_ID) REFERENCES Users(National_ID)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Operators (
    National_ID CHAR(10) NOT NULL,
    Work_Shift  VARCHAR(20) NOT NULL,
    CONSTRAINT pk_operators PRIMARY KEY (National_ID),
    CONSTRAINT fk_operators_user
        FOREIGN KEY (National_ID) REFERENCES Users(National_ID)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT chk_operators_shift
        CHECK (Work_Shift IN ('Morning', 'Afternoon', 'Night'))
) ENGINE=InnoDB;

CREATE TABLE Power_Plants (
    Plant_ID           VARCHAR(20) NOT NULL,
    Plant_Name         VARCHAR(100) NOT NULL,
    Owner_Info         VARCHAR(150) NOT NULL,
    Province           VARCHAR(50) NOT NULL,
    City               VARCHAR(50) NOT NULL,
    Exact_Address      VARCHAR(255) NOT NULL,
    Commissioning_Date DATE NOT NULL,
    CONSTRAINT pk_power_plants PRIMARY KEY (Plant_ID)
) ENGINE=InnoDB;

CREATE TABLE User_Plant_Assignments (
    National_ID           CHAR(10) NOT NULL,
    Plant_ID              VARCHAR(20) NOT NULL,
    Assignment_Start_Date DATE NOT NULL,
    Granted_Access_Level  VARCHAR(20) NOT NULL,
    CONSTRAINT pk_user_plant_assignments PRIMARY KEY (National_ID, Plant_ID),
    CONSTRAINT fk_upa_user
        FOREIGN KEY (National_ID) REFERENCES Users(National_ID)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_upa_plant
        FOREIGN KEY (Plant_ID) REFERENCES Power_Plants(Plant_ID)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT chk_upa_access_level
        CHECK (Granted_Access_Level IN ('ReadOnly', 'Control', 'FullAdmin'))
) ENGINE=InnoDB;

CREATE TABLE Register_Maps (
    Map_Code      VARCHAR(30) NOT NULL,
    Protocol_Name VARCHAR(50) NOT NULL,
    Version       VARCHAR(20) NOT NULL,
    CONSTRAINT pk_register_maps PRIMARY KEY (Map_Code)
) ENGINE=InnoDB;

CREATE TABLE Register_Map_Parameters (
    Map_Code       VARCHAR(30) NOT NULL,
    Parameter_Name VARCHAR(100) NOT NULL,
    CONSTRAINT pk_register_map_params PRIMARY KEY (Map_Code, Parameter_Name),
    CONSTRAINT fk_rmp_map
        FOREIGN KEY (Map_Code) REFERENCES Register_Maps(Map_Code)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Inverters (
    Serial_Number   VARCHAR(50) NOT NULL,
    Brand_Name      VARCHAR(50) NOT NULL,
    Model           VARCHAR(50) NOT NULL,
    Rated_Capacity  DECIMAL(10, 2) NOT NULL,
    Connection_Type VARCHAR(30) NOT NULL,
    Plant_ID        VARCHAR(20) NOT NULL,
    Map_Code        VARCHAR(30) NOT NULL,
    CONSTRAINT pk_inverters PRIMARY KEY (Serial_Number),
    CONSTRAINT fk_inverters_plant
        FOREIGN KEY (Plant_ID) REFERENCES Power_Plants(Plant_ID)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT fk_inverters_regmap
        FOREIGN KEY (Map_Code) REFERENCES Register_Maps(Map_Code)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT chk_inverters_capacity
        CHECK (Rated_Capacity > 0)
) ENGINE=InnoDB;

CREATE TABLE Panel_Strings (
    String_ID              VARCHAR(30) NOT NULL,
    Panel_Count            INT NOT NULL,
    Panel_Type             VARCHAR(50) NOT NULL,
    Section_Capacity       DECIMAL(10, 2) NOT NULL,
    Inverter_Serial_Number VARCHAR(50) NOT NULL,
    Wiring_Method          VARCHAR(20) NOT NULL,
    Input_Port_Number      INT NOT NULL,
    CONSTRAINT pk_panel_strings PRIMARY KEY (String_ID),
    CONSTRAINT fk_strings_inverter
        FOREIGN KEY (Inverter_Serial_Number) REFERENCES Inverters(Serial_Number)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT uq_strings_inverter_port
        UNIQUE (Inverter_Serial_Number, Input_Port_Number),
    CONSTRAINT chk_strings_positive
        CHECK (Panel_Count > 0 AND Section_Capacity > 0 AND Input_Port_Number > 0),
    CONSTRAINT chk_strings_wiring
        CHECK (Wiring_Method IN ('Series', 'Parallel'))
) ENGINE=InnoDB;

CREATE TABLE Performance_Data (
    Inverter_Serial_Number VARCHAR(50) NOT NULL,
    `Timestamp`            TIMESTAMP NOT NULL,
    Voltage                DECIMAL(8, 2) NOT NULL,
    Generated_Power        DECIMAL(10, 2) NOT NULL,
    Generated_Energy       DECIMAL(12, 2) NOT NULL,
    Frequency              DECIMAL(5, 2) NOT NULL,
    Temperature            DECIMAL(5, 2) NULL,
    Operating_Status       VARCHAR(30) NOT NULL,
    CONSTRAINT pk_performance_data PRIMARY KEY (Inverter_Serial_Number, `Timestamp`),
    CONSTRAINT fk_perf_inverter
        FOREIGN KEY (Inverter_Serial_Number) REFERENCES Inverters(Serial_Number)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT chk_perf_values
        CHECK (Voltage >= 0 AND Generated_Power >= 0 AND Generated_Energy >= 0 AND Frequency > 0)
) ENGINE=InnoDB;

CREATE INDEX idx_performance_timestamp ON Performance_Data (`Timestamp`);

CREATE OR REPLACE VIEW v_Power_Plant_Capacity AS
SELECT
    p.Plant_ID,
    p.Plant_Name,
    p.Province,
    p.City,
    p.Commissioning_Date,
    COALESCE(SUM(i.Rated_Capacity), 0.00) AS Total_Installed_Capacity
FROM Power_Plants p
LEFT JOIN Inverters i ON p.Plant_ID = i.Plant_ID
GROUP BY
    p.Plant_ID,
    p.Plant_Name,
    p.Province,
    p.City,
    p.Commissioning_Date;