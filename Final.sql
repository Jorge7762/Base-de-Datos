-- Habilitar soporte de llaves foráneas en SQLite
PRAGMA foreign_keys = ON;

-- ====================================================================
-- 1. TABLA: PERSONA
-- (Permite romper la referencia circular de FKs en la inserción inicial)
-- ====================================================================
CREATE TABLE Persona (
    Rut VARCHAR(12),
    nombre_completo VARCHAR(150) NOT NULL,
    direccion_correspondencia VARCHAR(255),
    salario DECIMAL(12, 2),
    sexo CHAR(1),
    fecha_nacimiento VARCHAR(10) NOT NULL,
    ID_Departamento INT,
    Rut_Supervisor VARCHAR(12),
    CONSTRAINT pk_persona PRIMARY KEY (Rut),
    CONSTRAINT fk_persona_supervisor FOREIGN KEY (Rut_Supervisor) REFERENCES Persona(Rut) ON DELETE SET NULL,
    CONSTRAINT fk_persona_departamento FOREIGN KEY (ID_Departamento) REFERENCES Departamento(ID_Departamento) ON DELETE SET NULL
);

-- ====================================================================
-- 2. TABLA: COMUNIDAD
-- ====================================================================
CREATE TABLE Comunidad (
    ID_comunidad INTEGER PRIMARY KEY AUTOINCREMENT,
    Nombre VARCHAR(100) NOT NULL,
    Direccion VARCHAR(255) NOT NULL,
    FechaInicioAdmin VARCHAR(10),
    Rut VARCHAR(12),
    CONSTRAINT fk_comunidad_persona FOREIGN KEY (Rut) REFERENCES Persona(Rut) ON DELETE SET NULL
);

-- ====================================================================
-- 3. TABLA: DEPARTAMENTO
-- ====================================================================
CREATE TABLE Departamento (
    ID_Departamento INTEGER PRIMARY KEY AUTOINCREMENT,
    Numero VARCHAR(10) NOT NULL,
    Metros_Cuadrados DECIMAL(6, 2) NOT NULL,
    porcentaje_prorrateo DECIMAL(5, 4) NOT NULL,
    Estado_Habitacion VARCHAR(20),
    ID_Comunidad INT NOT NULL,
    Rut_propietario VARCHAR(12) NOT NULL,
    CONSTRAINT fk_departamento_comunidad FOREIGN KEY (ID_Comunidad) REFERENCES Comunidad(ID_comunidad) ON DELETE CASCADE,
    CONSTRAINT fk_departamento_propietario FOREIGN KEY (Rut_propietario) REFERENCES Persona(Rut) ON DELETE RESTRICT
);

-- ====================================================================
-- 4. TABLA: ESTACIONAMIENTO
-- ====================================================================
CREATE TABLE Estacionamiento (
    ID_Estacionamiento INTEGER PRIMARY KEY AUTOINCREMENT,
    Numero VARCHAR(10) NOT NULL,
    Tipo VARCHAR(20),
    ID_Comunidad INT NOT NULL,
    Rut_Propietario VARCHAR(12),
    CONSTRAINT fk_estacionamiento_comunidad FOREIGN KEY (ID_Comunidad) REFERENCES Comunidad(ID_comunidad) ON DELETE CASCADE,
    CONSTRAINT fk_estacionamiento_propietario FOREIGN KEY (Rut_Propietario) REFERENCES Persona(Rut) ON DELETE SET NULL
);

-- ====================================================================
-- 5. TABLA: AREA_COMUN
-- ====================================================================
CREATE TABLE Area_Comun (
    ID_Area_Comun INTEGER PRIMARY KEY AUTOINCREMENT,
    Nombre VARCHAR(100) NOT NULL,
    Metros_Cuadrados DECIMAL(6, 2) NOT NULL,
    tipo_area VARCHAR(50),
    ID_Comunidad INT NOT NULL,
    CONSTRAINT fk_area_comunidad FOREIGN KEY (ID_Comunidad) REFERENCES Comunidad(ID_comunidad) ON DELETE CASCADE
);

-- ====================================================================
-- 6. TABLA: REGISTRO USO ÁREA COMÚN (Tabla intermedia con PK compuesta)
-- Nota: En tu diagrama figura con el mismo nombre "Área Común", pero es 
-- la tabla intermedia histórica de uso (RUT + ID_Area_Comun + fecha_registro)
-- ====================================================================
CREATE TABLE Uso_Area_Comun (
    ID_Area_Comun INT,
    Horas_Semanales INT NOT NULL,
    rut VARCHAR(12),
    fecha_registro VARCHAR(10),
    CONSTRAINT pk_uso_area_comun PRIMARY KEY (ID_Area_Comun, rut, fecha_registro),
    CONSTRAINT fk_uso_area FOREIGN KEY (ID_Area_Comun) REFERENCES Area_Comun(ID_Area_Comun) ON DELETE CASCADE,
    CONSTRAINT fk_uso_persona FOREIGN KEY (rut) REFERENCES Persona(Rut) ON DELETE CASCADE
);

-- ====================================================================
-- 7. TABLA: CARGA FAMILIAR
-- ====================================================================
CREATE TABLE Carga_Familiar (
    RUT_Familiar VARCHAR(12),
    nombre_completo VARCHAR(150) NOT NULL,
    Sexo CHAR(1),
    salario DECIMAL(12, 2),
    RUT_Residente_Principal VARCHAR(12) NOT NULL,
    Fecha_Nacimiento VARCHAR(10) NOT NULL,
    Parentesco VARCHAR(50) NOT NULL,
    CONSTRAINT pk_carga_familiar PRIMARY KEY (RUT_Familiar),
    CONSTRAINT fk_carga_residente FOREIGN KEY (RUT_Residente_Principal) REFERENCES Persona(Rut) ON DELETE CASCADE
);

-- ====================================================================
-- 8. TABLA: MANTENCION
-- ====================================================================
CREATE TABLE Mantencion (
    ID_Mantencion INTEGER PRIMARY KEY AUTOINCREMENT,
    Costo DECIMAL(12, 2) NOT NULL,
    Descripcion TEXT,
    Fecha_Ejecucion VARCHAR(10) NOT NULL,
    ID_Area_Comun INT NOT NULL,
    CONSTRAINT fk_mantencion_area FOREIGN KEY (ID_Area_Comun) REFERENCES Area_Comun(ID_Area_Comun) ON DELETE CASCADE
);

-- ====================================================================
-- 9. TABLA: GASTO COMUN (Gasto_Comun_General)
-- ====================================================================
CREATE TABLE Gasto_Comun (
    id_gasto_general INTEGER PRIMARY KEY AUTOINCREMENT,
    mes INT NOT NULL,
    año INT NOT NULL,
    Monto_Total_Acumulado DECIMAL(15, 2) NOT NULL,
    ID_Comunidad INT NOT NULL,
    CONSTRAINT fk_gasto_comunidad FOREIGN KEY (ID_Comunidad) REFERENCES Comunidad(ID_comunidad) ON DELETE CASCADE
);

-- ====================================================================
-- 10. TABLA: COBRO_INDIVIDUAL
-- ====================================================================
CREATE TABLE Cobro_Individual (
    ID_Cobro_Individual INTEGER PRIMARY KEY AUTOINCREMENT,
    monto_calculado DECIMAL(12, 2) NOT NULL,
    fecha_vencimiento VARCHAR(10) NOT NULL,
    estado_pago VARCHAR(20),
    Id_Gasto_General INT NOT NULL,
    Id_Departamento INT NOT NULL,
    CONSTRAINT fk_cobro_gasto FOREIGN KEY (Id_Gasto_General) REFERENCES Gasto_Comun(id_gasto_general) ON DELETE CASCADE,
    CONSTRAINT fk_cobro_departamento FOREIGN KEY (Id_Departamento) REFERENCES Departamento(ID_Departamento) ON DELETE CASCADE
);
INSERT INTO Persona (
    Rut, 
    nombre_completo, 
    direccion_correspondencia, 
    salario, 
    sexo, 
    fecha_nacimiento, 
    ID_Departamento, 
    Rut_Supervisor
) VALUES (
    '12.345.678-9', 
    'Gonzalo Muñoz', 
    'Av. El Sol 450', 
    1200000.00, 
    'M', 
    '12-10-1988', -- Formato VARCHAR(10) para fecha
    NULL,         -- Se deja en NULL inicialmente para evitar conflictos con Departamento
    NULL          -- Sin supervisor asignado de momento
);
select * from Persona
