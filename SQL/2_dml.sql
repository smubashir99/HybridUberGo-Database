-- ============================================================
--  UberGo Hybrid Relational-XML Database System
--  File: 2_dml.sql  |  DML - Sample Data Insertion
--  Module: Advanced Databases B9IS125  |  CA2
--  Dublin Business School
-- ============================================================

USE UberGoDB;
GO

-- ─────────────────────────────────────────────────────
-- INSERT: Riders (with XML RiderPreferences)
-- ─────────────────────────────────────────────────────
INSERT INTO Rider (FirstName, LastName, Email, Phone, DateOfBirth, RegistrationDate, IsActive, RiderPreferences)
VALUES
('Aoife', 'Murphy', 'aoife.murphy@email.ie', '0871234567', '1995-03-12', '2022-01-15', 1,
'<Preferences>
  <Language>EN</Language>
  <Notifications>
    <Email>true</Email><SMS>true</SMS><PushNotification>true</PushNotification>
  </Notifications>
  <PaymentMethod>Card</PaymentMethod>
  <AccessibilityNeeds>None</AccessibilityNeeds>
  <PreferredCategory>UberX</PreferredCategory>
</Preferences>'),

('Sean', 'O Brien', 'sean.obrien@email.ie', '0852345678', '1990-07-22', '2021-06-10', 1,
'<Preferences>
  <Language>EN</Language>
  <Notifications>
    <Email>true</Email><SMS>false</SMS><PushNotification>true</PushNotification>
  </Notifications>
  <PaymentMethod>Wallet</PaymentMethod>
  <AccessibilityNeeds>None</AccessibilityNeeds>
  <PreferredCategory>UberComfort</PreferredCategory>
</Preferences>'),

('Priya', 'Sharma', 'priya.sharma@email.ie', '0863456789', '1998-11-05', '2023-02-20', 1,
'<Preferences>
  <Language>EN</Language>
  <Notifications>
    <Email>false</Email><SMS>true</SMS><PushNotification>true</PushNotification>
  </Notifications>
  <PaymentMethod>Card</PaymentMethod>
  <AccessibilityNeeds>Wheelchair</AccessibilityNeeds>
  <PreferredCategory>UberXL</PreferredCategory>
</Preferences>'),

('Liam', 'Walsh', 'liam.walsh@email.ie', '0874567890', '1988-04-30', '2020-11-03', 1,
'<Preferences>
  <Language>GA</Language>
  <Notifications>
    <Email>true</Email><SMS>true</SMS><PushNotification>false</PushNotification>
  </Notifications>
  <PaymentMethod>Cash</PaymentMethod>
  <AccessibilityNeeds>None</AccessibilityNeeds>
  <PreferredCategory>UberX</PreferredCategory>
</Preferences>'),

('Fatima', 'Al-Hassan', 'fatima.alhassan@email.ie', '0835678901', '2000-09-18', '2024-01-08', 1,
'<Preferences>
  <Language>AR</Language>
  <Notifications>
    <Email>true</Email><SMS>false</SMS><PushNotification>true</PushNotification>
  </Notifications>
  <PaymentMethod>Card</PaymentMethod>
  <AccessibilityNeeds>None</AccessibilityNeeds>
  <PreferredCategory>UberBlack</PreferredCategory>
</Preferences>'),

('Cian', 'Kelly', 'cian.kelly@email.ie', '0876789012', '1993-12-25', '2022-08-14', 1,
'<Preferences>
  <Language>EN</Language>
  <Notifications>
    <Email>true</Email><SMS>true</SMS><PushNotification>true</PushNotification>
  </Notifications>
  <PaymentMethod>Wallet</PaymentMethod>
  <AccessibilityNeeds>None</AccessibilityNeeds>
  <PreferredCategory>UberGreen</PreferredCategory>
</Preferences>'),

('Niamh', 'Byrne', 'niamh.byrne@email.ie', '0847890123', '1997-06-14', '2023-05-25', 1,
'<Preferences>
  <Language>EN</Language>
  <Notifications>
    <Email>false</Email><SMS>false</SMS><PushNotification>true</PushNotification>
  </Notifications>
  <PaymentMethod>Card</PaymentMethod>
  <AccessibilityNeeds>None</AccessibilityNeeds>
  <PreferredCategory>UberX</PreferredCategory>
</Preferences>'),

-- Rider 8: Will be GDPR anonymised in test file
('Conor', 'Ryan', 'conor.ryan@email.ie', '0858901234', '1985-02-28', '2021-03-10', 1,
'<Preferences>
  <Language>EN</Language>
  <Notifications>
    <Email>true</Email><SMS>true</SMS><PushNotification>false</PushNotification>
  </Notifications>
  <PaymentMethod>Card</PaymentMethod>
  <AccessibilityNeeds>None</AccessibilityNeeds>
  <PreferredCategory>UberComfort</PreferredCategory>
</Preferences>');
GO

-- ─────────────────────────────────────────────────────
-- INSERT: Drivers (with XML DriverDocuments)
-- ─────────────────────────────────────────────────────
INSERT INTO Driver (FirstName, LastName, Email, Phone, LicenceNumber, Rating, IsAvailable, DriverDocuments)
VALUES
('James', 'Doyle', 'james.doyle@driver.ie', '0871111111', 'DL-IRL-001234', 4.85, 1,
'<Documents>
  <Licence><Number>DL-IRL-001234</Number><Expiry>2028-05-01</Expiry><Country>Ireland</Country></Licence>
  <Insurance><Provider>AXA Ireland</Provider><PolicyNo>AX-55001</PolicyNo><Expiry>2026-12-31</Expiry></Insurance>
  <BackgroundCheck>Passed</BackgroundCheck>
  <PSVLicence>PSV-2024-001</PSVLicence>
</Documents>'),

('Maria', 'Gonzalez', 'maria.gonzalez@driver.ie', '0852222222', 'DL-IRL-002345', 4.92, 1,
'<Documents>
  <Licence><Number>DL-IRL-002345</Number><Expiry>2027-09-15</Expiry><Country>Ireland</Country></Licence>
  <Insurance><Provider>Allianz</Provider><PolicyNo>AL-66002</PolicyNo><Expiry>2026-11-30</Expiry></Insurance>
  <BackgroundCheck>Passed</BackgroundCheck>
  <PSVLicence>PSV-2024-002</PSVLicence>
</Documents>'),

('Patrick', 'Connolly', 'pat.connolly@driver.ie', '0863333333', 'DL-IRL-003456', 4.60, 1,
'<Documents>
  <Licence><Number>DL-IRL-003456</Number><Expiry>2029-01-20</Expiry><Country>Ireland</Country></Licence>
  <Insurance><Provider>FBD Insurance</Provider><PolicyNo>FBD-77003</PolicyNo><Expiry>2027-03-31</Expiry></Insurance>
  <BackgroundCheck>Passed</BackgroundCheck>
  <PSVLicence>PSV-2023-003</PSVLicence>
</Documents>'),

('Ying', 'Zhang', 'ying.zhang@driver.ie', '0874444444', 'DL-IRL-004567', 4.78, 0, -- IsAvailable=0
'<Documents>
  <Licence><Number>DL-IRL-004567</Number><Expiry>2026-07-10</Expiry><Country>Ireland</Country></Licence>
  <Insurance><Provider>AXA Ireland</Provider><PolicyNo>AX-88004</PolicyNo><Expiry>2026-09-30</Expiry></Insurance>
  <BackgroundCheck>Passed</BackgroundCheck>
  <PSVLicence>PSV-2024-004</PSVLicence>
</Documents>'),

('Eamon', 'Fitzpatrick', 'eamon.fitz@driver.ie', '0855555555', 'DL-IRL-005678', 4.50, 1,
'<Documents>
  <Licence><Number>DL-IRL-005678</Number><Expiry>2027-04-22</Expiry><Country>Ireland</Country></Licence>
  <Insurance><Provider>Aviva Ireland</Provider><PolicyNo>AV-99005</PolicyNo><Expiry>2026-10-31</Expiry></Insurance>
  <BackgroundCheck>Passed</BackgroundCheck>
  <PSVLicence>PSV-2023-005</PSVLicence>
</Documents>');
GO

-- ─────────────────────────────────────────────────────
-- INSERT: Vehicles
-- ─────────────────────────────────────────────────────
INSERT INTO Vehicle (DriverID, Make, Model, Year, LicencePlate, Category, Colour)
VALUES
(1, 'Toyota',     'Corolla', 2021, '211-D-12345', 'UberX',       'Silver'),
(2, 'Toyota',     'Camry',   2022, '221-D-23456', 'UberComfort', 'Black'),
(3, 'Ford',       'Galaxy',  2020, '201-D-34567', 'UberXL',      'White'),
(4, 'Mercedes',   'E-Class', 2023, '231-D-45678', 'UberBlack',   'Black'),
(5, 'Volkswagen', 'Passat',  2019, '192-D-56789', 'UberX',       'Grey'),
(2, 'Tesla',      'Model 3', 2023, '231-D-67890', 'UberGreen',   'White'),
(1, 'Skoda',      'Octavia', 2022, '221-D-78901', 'UberComfort', 'Blue');
GO

-- ─────────────────────────────────────────────────────
-- INSERT: Promotions
-- ─────────────────────────────────────────────────────
INSERT INTO Promotion (PromoCode, DiscountPercent, ValidFrom, ValidTo, IsActive)
VALUES
('WELCOME20', 20.00, '2025-01-01', '2026-12-31', 1),
('SUMMER15',  15.00, '2025-06-01', '2025-08-31', 0),
('UBER10',    10.00, '2025-01-01', '2026-06-30', 1),
('NEWUSER25', 25.00, '2026-01-01', '2026-12-31', 1),
('LOYALTY5',   5.00, '2025-03-01', '2026-03-01', 1);
GO

-- ─────────────────────────────────────────────────────
-- INSERT: Trips (with XML TripNotes)
-- ─────────────────────────────────────────────────────
INSERT INTO Trip (RiderID, DriverID, VehicleID, PickupLocation, DropoffLocation, TripDate, Distance, Fare, Status, TripNotes)
VALUES
(1, 1, 1, 'Dublin Airport T1',         'Grand Canal Dock, D2',     '2025-11-10 08:30:00', 14.5, 28.50, 'Completed',
 '<TripInfo><SurgeMultiplier>1.0</SurgeMultiplier><SpecialRequest>None</SpecialRequest><Accessibility>None</Accessibility><PetFriendly>false</PetFriendly></TripInfo>'),

(2, 2, 2, 'Heuston Station, D8',       'Dundrum Town Centre, D14', '2025-11-11 14:15:00',  9.2, 19.75, 'Completed',
 '<TripInfo><SurgeMultiplier>1.2</SurgeMultiplier><SpecialRequest>Quiet ride please</SpecialRequest><Accessibility>None</Accessibility><PetFriendly>false</PetFriendly></TripInfo>'),

(3, 3, 3, 'Connolly Station, D1',      'Blanchardstown SC',        '2025-11-12 09:45:00', 12.8, 24.00, 'Completed',
 '<TripInfo><SurgeMultiplier>1.0</SurgeMultiplier><SpecialRequest>Wheelchair user</SpecialRequest><Accessibility>Wheelchair</Accessibility><PetFriendly>false</PetFriendly></TripInfo>'),

(4, 5, 5, 'Dun Laoghaire Pier',        'O Connell Street, D1',     '2025-11-13 18:00:00', 16.3, 31.50, 'Completed',
 '<TripInfo><SurgeMultiplier>1.5</SurgeMultiplier><SpecialRequest>None</SpecialRequest><Accessibility>None</Accessibility><PetFriendly>false</PetFriendly></TripInfo>'),

(5, 1, 1, 'Tallaght Hospital',         'St Stephens Green, D2',    '2025-11-14 11:20:00', 11.0, 21.00, 'Completed',
 '<TripInfo><SurgeMultiplier>1.0</SurgeMultiplier><SpecialRequest>Medical appointment</SpecialRequest><Accessibility>None</Accessibility><PetFriendly>false</PetFriendly></TripInfo>'),

(6, 2, 6, 'Grafton Street, D2',        'Dublin Airport T2',        '2025-11-15 06:00:00', 15.2, 35.00, 'Completed',
 '<TripInfo><SurgeMultiplier>1.3</SurgeMultiplier><SpecialRequest>Early airport run</SpecialRequest><Accessibility>None</Accessibility><PetFriendly>false</PetFriendly></TripInfo>'),

(7, 3, 3, 'Aviva Stadium, D4',         'Rathmines, D6',            '2025-11-16 22:30:00',  3.5, 12.00, 'Completed',
 '<TripInfo><SurgeMultiplier>2.0</SurgeMultiplier><SpecialRequest>Post-match surge</SpecialRequest><Accessibility>None</Accessibility><PetFriendly>false</PetFriendly></TripInfo>'),

(1, 5, 5, 'Pearse Street, D2',         'Swords, Co Dublin',        '2025-12-01 16:45:00', 20.1, 38.00, 'Completed',
 '<TripInfo><SurgeMultiplier>1.0</SurgeMultiplier><SpecialRequest>None</SpecialRequest><Accessibility>None</Accessibility><PetFriendly>true</PetFriendly></TripInfo>'),

(2, 1, 1, 'Dundrum, D14',              'Cork City Centre',         '2025-12-05 09:00:00',  0.1,  0.50, 'Cancelled',
 '<TripInfo><SurgeMultiplier>1.0</SurgeMultiplier><SpecialRequest>Cancelled by rider</SpecialRequest><Accessibility>None</Accessibility><PetFriendly>false</PetFriendly></TripInfo>'),

(3, 2, 2, 'Dublin Castle',             'Howth, Co Dublin',         '2026-04-01 10:00:00', 18.5, 34.00, 'Scheduled',
 '<TripInfo><SurgeMultiplier>1.0</SurgeMultiplier><SpecialRequest>Scenic route preferred</SpecialRequest><Accessibility>Wheelchair</Accessibility><PetFriendly>false</PetFriendly></TripInfo>');
GO

-- ─────────────────────────────────────────────────────
-- INSERT: Payments
-- ─────────────────────────────────────────────────────
INSERT INTO Payment (TripID, RiderID, Amount, PaymentMethod, PaymentDate, Status)
VALUES
(1, 1, 28.50, 'Card',   '2025-11-10 08:55:00', 'Completed'),
(2, 2, 19.75, 'Wallet', '2025-11-11 14:40:00', 'Completed'),
(3, 3, 24.00, 'Card',   '2025-11-12 10:10:00', 'Completed'),
(4, 4, 31.50, 'Cash',   '2025-11-13 18:35:00', 'Completed'),
(5, 5, 21.00, 'Card',   '2025-11-14 11:50:00', 'Completed'),
(6, 6, 35.00, 'Wallet', '2025-11-15 06:30:00', 'Completed'),
(7, 7, 12.00, 'Card',   '2025-11-16 23:00:00', 'Completed'),
(8, 1, 38.00, 'Card',   '2025-12-01 17:15:00', 'Completed'),
(9, 2,  0.50, 'Card',   '2025-12-05 09:05:00', 'Refunded');
GO

-- ─────────────────────────────────────────────────────
-- INSERT: Ratings (only for Completed trips)
-- ─────────────────────────────────────────────────────
INSERT INTO Rating (TripID, RiderID, DriverID, RiderRating, DriverRating, RiderComment, DriverComment, RatingDate)
VALUES
(1, 1, 1, 5, 5, 'Excellent driver, very professional!',     'Great passenger, easy trip.',     '2025-11-10'),
(2, 2, 2, 5, 4, 'Smooth ride, respected my quiet request.', 'Polite rider.',                   '2025-11-11'),
(3, 3, 3, 4, 5, 'Driver was very helpful with wheelchair.', 'Kind and patient rider.',         '2025-11-12'),
(4, 4, 5, 3, 4, 'A bit fast but got there on time.',        'Good rider, no issues.',          '2025-11-13'),
(5, 5, 1, 5, 5, 'Perfect ride to hospital, very calm.',     'Lovely passenger.',               '2025-11-14'),
(6, 6, 2, 5, 5, 'Early pickup, great service!',             'Very punctual rider.',            '2025-11-15'),
(7, 7, 3, 4, 4, 'Good in the post-match traffic.',          'Nice rider after the match.',     '2025-11-16'),
(8, 1, 5, 5, 5, 'Brilliant driver, loves dogs too!',        'Fun passenger with a dog.',       '2025-12-01');
GO

-- ─────────────────────────────────────────────────────
-- INSERT: RiderPromotions
-- ─────────────────────────────────────────────────────
INSERT INTO RiderPromotion (RiderID, PromoID, UsedDate, IsUsed)
VALUES
(1, 1, '2025-11-10', 1),
(2, 3, '2025-11-11', 1),
(3, 4, '2025-11-12', 1),
(4, 1, '2025-11-13', 1),
(5, 5, '2025-11-14', 1),
(6, 3, '2025-11-15', 1),
(7, 1, NULL,         0),
(1, 3, NULL,         0);
GO

PRINT '==============================================';
PRINT ' All Sample Data Inserted Successfully';
PRINT ' Riders: 8 | Drivers: 5 | Vehicles: 7';
PRINT ' Trips: 10 | Payments: 9 | Ratings: 8';
PRINT '==============================================';
GO
