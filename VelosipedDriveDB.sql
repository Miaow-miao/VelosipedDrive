/*
  База данных учебного проекта «ВелосипедДрайв».
  ВНИМАНИЕ: скрипт пересоздаёт таблицы внутри VelosipedDriveDB и удаляет данные
  в этих таблицах при повторном запуске. Используйте его только для этой учебной БД.
  Пароли включены как в исходной учебной таблице для демонстрации; для реальных систем
  пароли нужно хранить только в виде безопасных хешей.
*/
IF DB_ID(N'VelosipedDriveDB') IS NULL
    CREATE DATABASE VelosipedDriveDB;
GO
USE VelosipedDriveDB;
GO

IF OBJECT_ID(N'dbo.OrderItems', N'U') IS NOT NULL DROP TABLE dbo.OrderItems;
IF OBJECT_ID(N'dbo.Orders', N'U') IS NOT NULL DROP TABLE dbo.Orders;
IF OBJECT_ID(N'dbo.Products', N'U') IS NOT NULL DROP TABLE dbo.Products;
IF OBJECT_ID(N'dbo.PickupPoints', N'U') IS NOT NULL DROP TABLE dbo.PickupPoints;
IF OBJECT_ID(N'dbo.Users', N'U') IS NOT NULL DROP TABLE dbo.Users;
IF OBJECT_ID(N'dbo.Roles', N'U') IS NOT NULL DROP TABLE dbo.Roles;
IF OBJECT_ID(N'dbo.Suppliers', N'U') IS NOT NULL DROP TABLE dbo.Suppliers;
IF OBJECT_ID(N'dbo.Manufacturers', N'U') IS NOT NULL DROP TABLE dbo.Manufacturers;
IF OBJECT_ID(N'dbo.Categories', N'U') IS NOT NULL DROP TABLE dbo.Categories;
GO

CREATE TABLE dbo.Roles (
    RoleId INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    RoleName NVARCHAR(50) NOT NULL UNIQUE
);
CREATE TABLE dbo.Users (
    UserId INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    FullName NVARCHAR(150) NOT NULL,
    Login NVARCHAR(150) NOT NULL UNIQUE,
    Password NVARCHAR(100) NOT NULL,
    RoleId INT NOT NULL,
    CONSTRAINT FK_Users_Roles FOREIGN KEY (RoleId) REFERENCES dbo.Roles(RoleId)
);
CREATE TABLE dbo.Suppliers (
    SupplierId INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    SupplierName NVARCHAR(100) NOT NULL UNIQUE
);
CREATE TABLE dbo.Manufacturers (
    ManufacturerId INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    ManufacturerName NVARCHAR(100) NOT NULL UNIQUE
);
CREATE TABLE dbo.Categories (
    CategoryId INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    CategoryName NVARCHAR(150) NOT NULL UNIQUE
);
CREATE TABLE dbo.Products (
    ProductId INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    Article NVARCHAR(30) NOT NULL UNIQUE,
    ProductName NVARCHAR(300) NOT NULL,
    Unit NVARCHAR(30) NOT NULL,
    Price DECIMAL(12,2) NOT NULL CHECK (Price >= 0),
    SupplierId INT NOT NULL,
    ManufacturerId INT NOT NULL,
    CategoryId INT NOT NULL,
    Discount INT NOT NULL DEFAULT 0 CHECK (Discount BETWEEN 0 AND 100),
    StockQuantity INT NOT NULL DEFAULT 0 CHECK (StockQuantity >= 0),
    Description NVARCHAR(MAX) NULL,
    PhotoPath NVARCHAR(500) NULL,
    CONSTRAINT FK_Products_Suppliers FOREIGN KEY (SupplierId) REFERENCES dbo.Suppliers(SupplierId),
    CONSTRAINT FK_Products_Manufacturers FOREIGN KEY (ManufacturerId) REFERENCES dbo.Manufacturers(ManufacturerId),
    CONSTRAINT FK_Products_Categories FOREIGN KEY (CategoryId) REFERENCES dbo.Categories(CategoryId)
);
CREATE TABLE dbo.PickupPoints (
    PickupPointId INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    Address NVARCHAR(250) NOT NULL UNIQUE
);
CREATE TABLE dbo.Orders (
    OrderId INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    OrderDate DATE NULL,
    DeliveryDate DATE NULL,
    PickupPointId INT NOT NULL,
    CustomerId INT NOT NULL,
    PickupCode INT NOT NULL,
    Status NVARCHAR(50) NOT NULL,
    CONSTRAINT FK_Orders_PickupPoints FOREIGN KEY (PickupPointId) REFERENCES dbo.PickupPoints(PickupPointId),
    CONSTRAINT FK_Orders_Users FOREIGN KEY (CustomerId) REFERENCES dbo.Users(UserId)
);
CREATE TABLE dbo.OrderItems (
    OrderItemId INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    OrderId INT NOT NULL,
    ProductId INT NOT NULL,
    Quantity INT NOT NULL CHECK (Quantity > 0),
    CONSTRAINT FK_OrderItems_Orders FOREIGN KEY (OrderId) REFERENCES dbo.Orders(OrderId) ON DELETE CASCADE,
    CONSTRAINT FK_OrderItems_Products FOREIGN KEY (ProductId) REFERENCES dbo.Products(ProductId)
);
GO
SET IDENTITY_INSERT dbo.Roles ON;
INSERT INTO dbo.Roles (RoleId, RoleName) VALUES (1, N'Администратор');
INSERT INTO dbo.Roles (RoleId, RoleName) VALUES (2, N'Менеджер');
INSERT INTO dbo.Roles (RoleId, RoleName) VALUES (3, N'Авторизированный клиент');
SET IDENTITY_INSERT dbo.Roles OFF;
GO
SET IDENTITY_INSERT dbo.Users ON;
INSERT INTO dbo.Users (UserId, FullName, Login, Password, RoleId) VALUES (1, N'Никифорова Весения Николаевна', N'94d5ous@gmail.com', N'uzWC67', 1);
INSERT INTO dbo.Users (UserId, FullName, Login, Password, RoleId) VALUES (2, N'Сазонов Руслан Германович', N'uth4iz@mail.com', N'2L6KZG', 1);
INSERT INTO dbo.Users (UserId, FullName, Login, Password, RoleId) VALUES (3, N'Одинцов Серафим Артёмович', N'5d4zbu@tutanota.com', N'rwVDh9', 1);
INSERT INTO dbo.Users (UserId, FullName, Login, Password, RoleId) VALUES (4, N'Ситдикова Елена Анатольевна', N'ptec8ym@yahoo.com', N'LdNyos', 2);
INSERT INTO dbo.Users (UserId, FullName, Login, Password, RoleId) VALUES (5, N'Ворсин Петр Евгеньевич', N'1qz4kw@mail.com', N'gynQMT', 2);
INSERT INTO dbo.Users (UserId, FullName, Login, Password, RoleId) VALUES (6, N'Старикова Елена Павловна', N'4np6se@mail.com', N'AtnDjr', 2);
INSERT INTO dbo.Users (UserId, FullName, Login, Password, RoleId) VALUES (7, N'Никифорова Анна Семеновна', N'yzls62@outlook.com', N'JlFRCZ', 3);
INSERT INTO dbo.Users (UserId, FullName, Login, Password, RoleId) VALUES (8, N'Стелина Евгения Петровна', N'1diph5e@tutanota.com', N'8ntwUp', 3);
INSERT INTO dbo.Users (UserId, FullName, Login, Password, RoleId) VALUES (9, N'Михайлюк Анна Вячеславовна', N'tjde7c@yahoo.com', N'YOyhfR', 3);
INSERT INTO dbo.Users (UserId, FullName, Login, Password, RoleId) VALUES (10, N'Степанов Михаил Артёмович', N'wpmrc3do@tutanota.com', N'RSbvHv', 3);
SET IDENTITY_INSERT dbo.Users OFF;
GO
INSERT INTO dbo.Suppliers (SupplierName) VALUES
(N'ВелоСтрана'),
(N'ЯндексМаркет'),
(N'Скилс'),
(N'ПерспективаГрупп'),
(N'kari');
GO
INSERT INTO dbo.Manufacturers (ManufacturerName) VALUES
(N'Slash'),
(N'Shimano'),
(N'Skill bike'),
(N'NEXT'),
(N'Aero'),
(N'Fizard'),
(N'kari');
GO
INSERT INTO dbo.Categories (CategoryName) VALUES
(N'Велосипед взрослый горный'),
(N'Велосипед городской подростковый'),
(N'Велосипед городской взрослый'),
(N'Велосипед детский горный'),
(N'Велосипед детский городской');
GO
INSERT INTO dbo.Products (Article, ProductName, Unit, Price, SupplierId, ManufacturerId, CategoryId, Discount, StockQuantity, Description, PhotoPath)
SELECT N'А112Т4', N'Велосипед взрослый горный Slash Stream 27.5 колеса (2025) 17" Черный (162-172 см)', N'шт.', 19775.00, (SELECT SupplierId FROM dbo.Suppliers WHERE SupplierName=N'ВелоСтрана'), (SELECT ManufacturerId FROM dbo.Manufacturers WHERE ManufacturerName=N'Slash'), (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N'Велосипед взрослый горный'), 30, 15, N'Горный велосипед Slash Stream 27.5 (2025) – легкий и надежный компаньон для поездок по пересеченной местности. Мощные шатуны интенсивно передают усилия мышц на вал каретки.', N'путь к фото'
UNION ALL SELECT N'G843H5', N'Велосипед взрослый горный Slash Stream 27.5 колеса (2025) 19" Синий (172-182 см)', N'шт.', 19791.00, (SELECT SupplierId FROM dbo.Suppliers WHERE SupplierName=N'ВелоСтрана'), (SELECT ManufacturerId FROM dbo.Manufacturers WHERE ManufacturerName=N'Slash'), (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N'Велосипед взрослый горный'), 30, 9, N'В комплектацию включены дисковые механические тормоза RPT DSC-310. Особый упор разработчики рамы данной модели сделали на увеличение прочности мест наибольшей нагрузки.', N'путь к фото'
UNION ALL SELECT N'D325D4', N'Велосипед городской подростковый серый', N'шт.', 9919.00, (SELECT SupplierId FROM dbo.Suppliers WHERE SupplierName=N'ЯндексМаркет'), (SELECT ManufacturerId FROM dbo.Manufacturers WHERE ManufacturerName=N'Shimano'), (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N'Велосипед городской подростковый'), 5, 12, N'Городской подростковый велосипед - идеальный выбор для активного образа жизни!
Откройте для себя комфорт и свободу передвижения с нашим стильным городским велосипедом.', N'путь к фото'
UNION ALL SELECT N'S432T5', N'Велосипед Skill Bike 3051, городской, 21 скорость, сталь, 29" колеса, черно-красный', N'шт.', 16442.00, (SELECT SupplierId FROM dbo.Suppliers WHERE SupplierName=N'Скилс'), (SELECT ManufacturerId FROM dbo.Manufacturers WHERE ManufacturerName=N'Skill bike'), (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N'Велосипед городской взрослый'), 15, 15, N'SKILL BIKE модель 3051 - горный велосипед на спицах, обеспечивающий уверенную и комфортную езду как по городским улицам, так и по горной местности.', N'путь к фото'
UNION ALL SELECT N'F325D4', N'Велосипед Skillbike 3052, горный, складной, рама 17 дюймов, колеса 26 дюймов, 21 скорость', N'шт.', 17985.00, (SELECT SupplierId FROM dbo.Suppliers WHERE SupplierName=N'Скилс'), (SELECT ManufacturerId FROM dbo.Manufacturers WHERE ManufacturerName=N'Skill bike'), (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N'Велосипед взрослый горный'), 18, 50, N'SKILL BIKE модель 3052 - велосипед складной, предназначен для тех, кто ценит комфорт, стиль и максимальную мобильность. Горный велосипед легко помещается в багажник и идеально подходит для активных поездок в городской суете.', N'путь к фото'
UNION ALL SELECT N'G432G6', N'Велосипед Skill Bike 3053, горный, двухподвесный, рама 17 дюймов, колеса 26 дюймов, 21 скорость', N'шт.', 17621.00, (SELECT SupplierId FROM dbo.Suppliers WHERE SupplierName=N'Скилс'), (SELECT ManufacturerId FROM dbo.Manufacturers WHERE ManufacturerName=N'Skill bike'), (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N'Велосипед взрослый горный'), 20, 0, N'SKILL BIKE модель 3053 - горный велосипед на литых дисках, имеет амортизаторы как на переднем, так и на заднем колесе.', N'путь к фото'
UNION ALL SELECT N'H542F5', N'Велосипед MILANO M300, горный, для взрослых, 26", 7 скоростей', N'шт.', 13509.00, (SELECT SupplierId FROM dbo.Suppliers WHERE SupplierName=N'ПерспективаГрупп'), (SELECT ManufacturerId FROM dbo.Manufacturers WHERE ManufacturerName=N'NEXT'), (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N'Велосипед взрослый горный'), 4, 5, N'Горный велосипед MILANO M300 с диаметром колес 26 дюйма подойдет для подростков и взрослых, без усилий позволит преодолевать любые непроходимые каменистые поверхности и зоны бездорожья.', N'путь к фото'
UNION ALL SELECT N'C346F5', N'Горный велосипед скоростной, колёса 24", рама - 14", черно-красный', N'шт.', 15212.00, (SELECT SupplierId FROM dbo.Suppliers WHERE SupplierName=N'ПерспективаГрупп'), (SELECT ManufacturerId FROM dbo.Manufacturers WHERE ManufacturerName=N'Aero'), (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N'Велосипед детский горный'), 5, 4, N'Горный велосипед – это надежный и стильный выбор для любителей активного отдыха. Удобное седло из искусственной кожи и наличие подножки добавляют удобства во время поездок.', N'путь к фото'
UNION ALL SELECT N'F256G6', N'26" Велосипед Fizard, 15" алюминий, дисковые тормоза, 21 скорость, серый', N'шт.', 15126.00, (SELECT SupplierId FROM dbo.Suppliers WHERE SupplierName=N'ПерспективаГрупп'), (SELECT ManufacturerId FROM dbo.Manufacturers WHERE ManufacturerName=N'Fizard'), (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N'Велосипед детский горный'), 25, 3, N'Горный велосипед Fizard — надёжный универсальный маунтинбайк для города и бездорожья.', N'путь к фото'
UNION ALL SELECT N'J532V5', N'Велосипед двухколесный детский 14 дюймов, со светящимися колесами, черный', N'шт.', 6417.00, (SELECT SupplierId FROM dbo.Suppliers WHERE SupplierName=N'kari'), (SELECT ManufacturerId FROM dbo.Manufacturers WHERE ManufacturerName=N'kari'), (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N'Велосипед детский городской'), 8, 6, N'Велосипед двухколесный детский 14 дюймов от Kari - это надежный и безопасный транспорт для вашего ребенка.', N'путь к фото';
GO
SET IDENTITY_INSERT dbo.PickupPoints ON;
INSERT INTO dbo.PickupPoints (PickupPointId, Address) VALUES (1, N'420151, г. Лесной, ул. Вишневая, 32');
INSERT INTO dbo.PickupPoints (PickupPointId, Address) VALUES (2, N'125061, г. Лесной, ул. Подгорная, 8');
INSERT INTO dbo.PickupPoints (PickupPointId, Address) VALUES (3, N'630370, г. Лесной, ул. Шоссейная, 24');
INSERT INTO dbo.PickupPoints (PickupPointId, Address) VALUES (4, N'400562, г. Лесной, ул. Зеленая, 32');
INSERT INTO dbo.PickupPoints (PickupPointId, Address) VALUES (5, N'614510, г. Лесной, ул. Маяковского, 47');
INSERT INTO dbo.PickupPoints (PickupPointId, Address) VALUES (6, N'410542, г. Лесной, ул. Светлая, 46');
INSERT INTO dbo.PickupPoints (PickupPointId, Address) VALUES (7, N'620839, г. Лесной, ул. Цветочная, 8');
INSERT INTO dbo.PickupPoints (PickupPointId, Address) VALUES (8, N'443890, г. Лесной, ул. Коммунистическая, 1');
INSERT INTO dbo.PickupPoints (PickupPointId, Address) VALUES (9, N'603379, г. Лесной, ул. Спортивная, 46');
INSERT INTO dbo.PickupPoints (PickupPointId, Address) VALUES (10, N'603721, г. Лесной, ул. Гоголя, 41');
INSERT INTO dbo.PickupPoints (PickupPointId, Address) VALUES (11, N'410172, г. Лесной, ул. Северная, 13');
INSERT INTO dbo.PickupPoints (PickupPointId, Address) VALUES (12, N'614611, г. Лесной, ул. Молодежная, 50');
INSERT INTO dbo.PickupPoints (PickupPointId, Address) VALUES (13, N'454311, г.Лесной, ул. Новая, 19');
INSERT INTO dbo.PickupPoints (PickupPointId, Address) VALUES (14, N'660007, г.Лесной, ул. Октябрьская, 19');
INSERT INTO dbo.PickupPoints (PickupPointId, Address) VALUES (15, N'603036, г. Лесной, ул. Садовая, 4');
INSERT INTO dbo.PickupPoints (PickupPointId, Address) VALUES (16, N'394060, г.Лесной, ул. Фрунзе, 43');
INSERT INTO dbo.PickupPoints (PickupPointId, Address) VALUES (17, N'410661, г. Лесной, ул. Школьная, 50');
INSERT INTO dbo.PickupPoints (PickupPointId, Address) VALUES (18, N'625590, г. Лесной, ул. Коммунистическая, 20');
INSERT INTO dbo.PickupPoints (PickupPointId, Address) VALUES (19, N'625683, г. Лесной, ул. 8 Марта');
INSERT INTO dbo.PickupPoints (PickupPointId, Address) VALUES (20, N'450983, г.Лесной, ул. Комсомольская, 26');
INSERT INTO dbo.PickupPoints (PickupPointId, Address) VALUES (21, N'394782, г. Лесной, ул. Чехова, 3');
INSERT INTO dbo.PickupPoints (PickupPointId, Address) VALUES (22, N'603002, г. Лесной, ул. Дзержинского, 28');
INSERT INTO dbo.PickupPoints (PickupPointId, Address) VALUES (23, N'450558, г. Лесной, ул. Набережная, 30');
INSERT INTO dbo.PickupPoints (PickupPointId, Address) VALUES (24, N'344288, г. Лесной, ул. Чехова, 1');
INSERT INTO dbo.PickupPoints (PickupPointId, Address) VALUES (25, N'614164, г.Лесной,  ул. Степная, 30');
INSERT INTO dbo.PickupPoints (PickupPointId, Address) VALUES (26, N'394242, г. Лесной, ул. Коммунистическая, 43');
INSERT INTO dbo.PickupPoints (PickupPointId, Address) VALUES (27, N'660540, г. Лесной, ул. Солнечная, 25');
INSERT INTO dbo.PickupPoints (PickupPointId, Address) VALUES (28, N'125837, г. Лесной, ул. Шоссейная, 40');
INSERT INTO dbo.PickupPoints (PickupPointId, Address) VALUES (29, N'125703, г. Лесной, ул. Партизанская, 49');
INSERT INTO dbo.PickupPoints (PickupPointId, Address) VALUES (30, N'625283, г. Лесной, ул. Победы, 46');
INSERT INTO dbo.PickupPoints (PickupPointId, Address) VALUES (31, N'614753, г. Лесной, ул. Полевая, 35');
INSERT INTO dbo.PickupPoints (PickupPointId, Address) VALUES (32, N'426030, г. Лесной, ул. Маяковского, 44');
INSERT INTO dbo.PickupPoints (PickupPointId, Address) VALUES (33, N'450375, г. Лесной ул. Клубная, 44');
INSERT INTO dbo.PickupPoints (PickupPointId, Address) VALUES (34, N'625560, г. Лесной, ул. Некрасова, 12');
INSERT INTO dbo.PickupPoints (PickupPointId, Address) VALUES (35, N'630201, г. Лесной, ул. Комсомольская, 17');
INSERT INTO dbo.PickupPoints (PickupPointId, Address) VALUES (36, N'190949, г. Лесной, ул. Мичурина, 26');
SET IDENTITY_INSERT dbo.PickupPoints OFF;
GO
SET IDENTITY_INSERT dbo.Orders ON;
INSERT INTO dbo.Orders (OrderId, OrderDate, DeliveryDate, PickupPointId, CustomerId, PickupCode, Status) SELECT 1, '2023-02-27', '2023-04-20', 1, (SELECT UserId FROM dbo.Users WHERE FullName=N'Степанов Михаил Артёмович'), 901, N'Новый';
INSERT INTO dbo.Orders (OrderId, OrderDate, DeliveryDate, PickupPointId, CustomerId, PickupCode, Status) SELECT 2, '2022-09-28', '2023-04-21', 11, (SELECT UserId FROM dbo.Users WHERE FullName=N'Никифорова Весения Николаевна'), 902, N'Новый';
INSERT INTO dbo.Orders (OrderId, OrderDate, DeliveryDate, PickupPointId, CustomerId, PickupCode, Status) SELECT 3, '2023-03-21', '2023-04-22', 2, (SELECT UserId FROM dbo.Users WHERE FullName=N'Сазонов Руслан Германович'), 903, N'Новый';
INSERT INTO dbo.Orders (OrderId, OrderDate, DeliveryDate, PickupPointId, CustomerId, PickupCode, Status) SELECT 4, '2023-02-20', '2023-04-23', 11, (SELECT UserId FROM dbo.Users WHERE FullName=N'Одинцов Серафим Артёмович'), 904, N'Завершен';
INSERT INTO dbo.Orders (OrderId, OrderDate, DeliveryDate, PickupPointId, CustomerId, PickupCode, Status) SELECT 5, '2023-03-17', '2023-04-24', 2, (SELECT UserId FROM dbo.Users WHERE FullName=N'Степанов Михаил Артёмович'), 905, N'Завершен';
INSERT INTO dbo.Orders (OrderId, OrderDate, DeliveryDate, PickupPointId, CustomerId, PickupCode, Status) SELECT 6, '2023-03-01', '2023-04-25', 15, (SELECT UserId FROM dbo.Users WHERE FullName=N'Никифорова Весения Николаевна'), 906, N'Завершен';
INSERT INTO dbo.Orders (OrderId, OrderDate, DeliveryDate, PickupPointId, CustomerId, PickupCode, Status) SELECT 7, NULL, '2023-04-26', 3, (SELECT UserId FROM dbo.Users WHERE FullName=N'Сазонов Руслан Германович'), 907, N'Завершен';
INSERT INTO dbo.Orders (OrderId, OrderDate, DeliveryDate, PickupPointId, CustomerId, PickupCode, Status) SELECT 8, '2023-03-31', '2023-04-27', 19, (SELECT UserId FROM dbo.Users WHERE FullName=N'Одинцов Серафим Артёмович'), 908, N'Новый';
INSERT INTO dbo.Orders (OrderId, OrderDate, DeliveryDate, PickupPointId, CustomerId, PickupCode, Status) SELECT 9, '2023-04-02', '2023-04-28', 5, (SELECT UserId FROM dbo.Users WHERE FullName=N'Степанов Михаил Артёмович'), 909, N'Новый';
INSERT INTO dbo.Orders (OrderId, OrderDate, DeliveryDate, PickupPointId, CustomerId, PickupCode, Status) SELECT 10, '2023-04-03', '2023-04-29', 19, (SELECT UserId FROM dbo.Users WHERE FullName=N'Степанов Михаил Артёмович'), 910, N'Новый';
SET IDENTITY_INSERT dbo.Orders OFF;
GO
INSERT INTO dbo.OrderItems (OrderId, ProductId, Quantity) SELECT 1, ProductId, 2 FROM dbo.Products WHERE Article=N'А112Т4';
INSERT INTO dbo.OrderItems (OrderId, ProductId, Quantity) SELECT 1, ProductId, 2 FROM dbo.Products WHERE Article=N'G843H5';
INSERT INTO dbo.OrderItems (OrderId, ProductId, Quantity) SELECT 2, ProductId, 1 FROM dbo.Products WHERE Article=N'G843H5';
INSERT INTO dbo.OrderItems (OrderId, ProductId, Quantity) SELECT 2, ProductId, 1 FROM dbo.Products WHERE Article=N'А112Т4';
INSERT INTO dbo.OrderItems (OrderId, ProductId, Quantity) SELECT 3, ProductId, 10 FROM dbo.Products WHERE Article=N'D325D4';
INSERT INTO dbo.OrderItems (OrderId, ProductId, Quantity) SELECT 3, ProductId, 10 FROM dbo.Products WHERE Article=N'S432T5';
INSERT INTO dbo.OrderItems (OrderId, ProductId, Quantity) SELECT 4, ProductId, 5 FROM dbo.Products WHERE Article=N'F325D4';
INSERT INTO dbo.OrderItems (OrderId, ProductId, Quantity) SELECT 4, ProductId, 4 FROM dbo.Products WHERE Article=N'D325D4';
INSERT INTO dbo.OrderItems (OrderId, ProductId, Quantity) SELECT 5, ProductId, 20 FROM dbo.Products WHERE Article=N'G432G6';
INSERT INTO dbo.OrderItems (OrderId, ProductId, Quantity) SELECT 5, ProductId, 20 FROM dbo.Products WHERE Article=N'H542F5';
INSERT INTO dbo.OrderItems (OrderId, ProductId, Quantity) SELECT 6, ProductId, 2 FROM dbo.Products WHERE Article=N'А112Т4';
INSERT INTO dbo.OrderItems (OrderId, ProductId, Quantity) SELECT 6, ProductId, 2 FROM dbo.Products WHERE Article=N'G843H5';
INSERT INTO dbo.OrderItems (OrderId, ProductId, Quantity) SELECT 7, ProductId, 3 FROM dbo.Products WHERE Article=N'C346F5';
INSERT INTO dbo.OrderItems (OrderId, ProductId, Quantity) SELECT 7, ProductId, 3 FROM dbo.Products WHERE Article=N'F256G6';
INSERT INTO dbo.OrderItems (OrderId, ProductId, Quantity) SELECT 8, ProductId, 1 FROM dbo.Products WHERE Article=N'F325D4';
INSERT INTO dbo.OrderItems (OrderId, ProductId, Quantity) SELECT 8, ProductId, 1 FROM dbo.Products WHERE Article=N'G432G6';
INSERT INTO dbo.OrderItems (OrderId, ProductId, Quantity) SELECT 9, ProductId, 5 FROM dbo.Products WHERE Article=N'J532V5';
INSERT INTO dbo.OrderItems (OrderId, ProductId, Quantity) SELECT 9, ProductId, 1 FROM dbo.Products WHERE Article=N'F256G6';
INSERT INTO dbo.OrderItems (OrderId, ProductId, Quantity) SELECT 10, ProductId, 5 FROM dbo.Products WHERE Article=N'F256G6';
INSERT INTO dbo.OrderItems (OrderId, ProductId, Quantity) SELECT 10, ProductId, 5 FROM dbo.Products WHERE Article=N'J532V5';
GO
-- Быстрая проверка после выполнения скрипта
SELECT COUNT(*) AS ProductsCount FROM dbo.Products;
SELECT COUNT(*) AS UsersCount FROM dbo.Users;
SELECT COUNT(*) AS OrdersCount FROM dbo.Orders;
SELECT COUNT(*) AS OrderItemsCount FROM dbo.OrderItems;
