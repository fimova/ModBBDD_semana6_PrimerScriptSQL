-- instrucciones de borrado previo para asegurar ejecución limpia con CASCADE CONSTRAINT para eliminar restricciones asociadas
DROP TABLE banco CASCADE CONSTRAINTS;

DROP TABLE ciudad CASCADE CONSTRAINTS;

DROP TABLE comuna CASCADE CONSTRAINTS;

DROP TABLE diagnostico CASCADE CONSTRAINTS;

DROP TABLE digitador CASCADE CONSTRAINTS;

DROP TABLE dosis CASCADE CONSTRAINTS;

DROP TABLE especialidad CASCADE CONSTRAINTS;

DROP TABLE medicamento CASCADE CONSTRAINTS;

DROP TABLE medico CASCADE CONSTRAINTS;

DROP TABLE paciente CASCADE CONSTRAINTS;

DROP TABLE pago CASCADE CONSTRAINTS;

DROP TABLE receta CASCADE CONSTRAINTS;

DROP TABLE receta_medicamento CASCADE CONSTRAINTS;

DROP TABLE region CASCADE CONSTRAINTS;

DROP TABLE tipo_receta CASCADE CONSTRAINTS;

DROP TABLE via_admin CASCADE CONSTRAINTS;

-- tablas a crear según caso 1:

-- tabla asociada a pago para pagos por transferencia
CREATE TABLE banco (
    id_banco     NUMBER(2) NOT NULL,
    nombre_banco VARCHAR2(25) NOT NULL,
    CONSTRAINT pk_banco PRIMARY KEY ( id_banco )
);

-- tabla de especialidades médicas
CREATE TABLE especialidad (
    id_especialidad NUMBER(2) GENERATED ALWAYS AS IDENTITY,
    CONSTRAINT pk_especialidad PRIMARY KEY ( id_especialidad )
);

-- tabla para diagnósticos, relacionado a receta
CREATE TABLE diagnostico (
    id_diagnostico NUMBER(3) NOT NULL,
    nombre_diag    VARCHAR2(25) NOT NULL,
    CONSTRAINT pk_diagnostico PRIMARY KEY ( id_diagnostico )
);

-- tabla para dosis aplicada al medicamento de cada receta
CREATE TABLE dosis (
    id_dosis          INTEGER NOT NULL,
    unidades          INTEGER NOT NULL,
    frecuencia        VARCHAR2(50) NOT NULL,
    duracion_tto_dias INTEGER NOT NULL,
    CONSTRAINT pk_dosis PRIMARY KEY ( id_dosis )
);

-- tabla de via de administración relacionada al medicamento
CREATE TABLE via_admin (
    id_tipo_via NUMBER(3) NOT NULL,
    nombre_via  VARCHAR2(15) NOT NULL,
    CONSTRAINT pk_via_admin PRIMARY KEY ( id_tipo_via )
);

-- tabla de tipo de receta (magistral, digital, veterinaria, etc)
-- se dejó como una tabla aparte en caso de que cada tipo tenga requerimientos propios a futuro
CREATE TABLE tipo_receta (
    id_tipo_receta     NUMBER(3) NOT NULL,
    nombre_tipo_receta VARCHAR2(15) NOT NULL,
    CONSTRAINT pk_tipo_receta PRIMARY KEY ( id_tipo_receta )
);

-- tabla de regiones
CREATE TABLE region (
    id_region NUMBER(2) NOT NULL,
    CONSTRAINT pk_region PRIMARY KEY ( id_region )
);

-- tabla de comunas
CREATE TABLE comuna (
    id_comuna        NUMBER(4) GENERATED ALWAYS AS IDENTITY START WITH 1101,
    region_id_region NUMBER(2) NOT NULL,
    CONSTRAINT pk_comuna PRIMARY KEY ( id_comuna ),
    CONSTRAINT fk_comuna_region FOREIGN KEY ( region_id_region ) REFERENCES region ( id_region )
);

-- tabla de medicamentos
CREATE TABLE medicamento (
    id_medicamento     NUMBER(7) NOT NULL,
    nombre_medicamento VARCHAR2(25) NOT NULL,
    stock_disponible   INTEGER NOT NULL,
    tipo_medicamento   VARCHAR2(15) NOT NULL
        CONSTRAINT ck_tipo_medicamento CHECK ( tipo_medicamento IN ( 'generico', 'marca' ) ),
    CONSTRAINT pk_medicamento PRIMARY KEY ( id_medicamento )
);

-- tabla de médicos del consultorio
CREATE TABLE medico (
    rut_medico                   VARCHAR2(25) NOT NULL,
    dv_medico                    CHAR(1) NOT NULL CONSTRAINT ck_dv_medico CHECK (dv_medico IN ('0','1','2','3','4','5','6','7','8','9','K')),
    pnombre_med                  VARCHAR2(25) NOT NULL,
    snombre_med                  VARCHAR2(25),
    papellido_med                VARCHAR2(25) NOT NULL,
    sapellido_med                VARCHAR2(25),
    telefono_med                 NUMBER(11) NOT NULL CONSTRAINT un_telefono_med UNIQUE,
    especialidad_id_especialidad NUMBER(2) NOT NULL,
    CONSTRAINT pk_medico PRIMARY KEY ( rut_medico ),
    CONSTRAINT fk_medico_especialidad FOREIGN KEY ( especialidad_id_especialidad ) REFERENCES especialidad ( id_especialidad )
);

-- tabla de digitadores encargados de ingresar las recetas al sistema
CREATE TABLE digitador (
    rut_digitador        NUMBER(20) NOT NULL,
    dv_digitador        CHAR(1) NOT NULL CONSTRAINT ck_dv_digitador CHECK (dv_digitador IN ('0','1','2','3','4','5','6','7','8','9','K')),
    pnombre_digitador   VARCHAR2(25) NOT NULL,
    papellido_digitador VARCHAR2(25) NOT NULL,
    CONSTRAINT pk_digitador PRIMARY KEY ( rut_digitador )
);

-- tabla de ciudades relacionada a comuna
CREATE TABLE ciudad (
    id_ciudad        NUMBER(1) NOT NULL,
    comuna_id_comuna NUMBER(4) NOT NULL,
    CONSTRAINT pk_ciudad PRIMARY KEY ( id_ciudad ),
    CONSTRAINT fk_ciudad_comuna FOREIGN KEY ( comuna_id_comuna ) REFERENCES comuna ( id_comuna )
);

-- tabla de pacientes del consultorio
CREATE TABLE paciente (
    rut_pac          VARCHAR2(25) NOT NULL,
    dv_pac           CHAR(1) NOT NULL CONSTRAINT ck_dv_pac CHECK (dv_pac IN ('0','1','2','3','4','5','6','7','8','9','K')),
    pnombre_pac      VARCHAR2(25) NOT NULL,
    snombre_pac      VARCHAR2(25),
    papellido_pac    VARCHAR2(25) NOT NULL,
    sapellido_pac    VARCHAR2(25),
    fecha_nac        DATE NOT NULL,
    telefono         NUMBER(11) NOT NULL,
    calle            VARCHAR2(25) NOT NULL,
    numeracion       NUMBER(5) NOT NULL,
    ciudad_id_ciudad NUMBER(1) NOT NULL,
    CONSTRAINT pk_paciente PRIMARY KEY ( rut_pac ),
    CONSTRAINT fk_paciente_ciudad FOREIGN KEY ( ciudad_id_ciudad ) REFERENCES ciudad ( id_ciudad )
);

-- tabla de recetas médicas, relacionada a paciente, médico, digitador y diagnóstico
CREATE TABLE receta (
    id_receta                  NUMBER(7) NOT NULL,
    fecha_emision              DATE NOT NULL,
    observaciones              VARCHAR2(500),
    fecha_vencimiento          DATE,
    diagnostico_id_diagnostico NUMBER(3) NOT NULL,
    paciente_rut_pac           VARCHAR2(25) NOT NULL,
    digitador_rut_digitador     NUMBER(20) NOT NULL,
    medico_rut_medico          VARCHAR2(25) NOT NULL,
    tipo_receta_id_tipo_receta NUMBER(3) NOT NULL,
    CONSTRAINT pk_receta PRIMARY KEY ( id_receta ),
    CONSTRAINT fk_receta_diagnostico FOREIGN KEY ( diagnostico_id_diagnostico ) REFERENCES diagnostico ( id_diagnostico ),
    CONSTRAINT fk_receta_digitador FOREIGN KEY ( digitador_rut_digitador ) REFERENCES digitador ( rut_digitador ),
    CONSTRAINT fk_receta_medico FOREIGN KEY ( medico_rut_medico ) REFERENCES medico ( rut_medico ),
    CONSTRAINT fk_receta_paciente FOREIGN KEY ( paciente_rut_pac ) REFERENCES paciente ( rut_pac ),
    CONSTRAINT fk_receta_tipo_receta FOREIGN KEY ( tipo_receta_id_tipo_receta ) REFERENCES tipo_receta ( id_tipo_receta )
);

-- tabla de pago relacionado a receta, con método de pago y banco opcional para transferencias
CREATE TABLE pago (
    id_boleta        NUMBER(6) NOT NULL,
    fecha_pago       DATE NOT NULL,
    monto_pago       INTEGER NOT NULL,
    receta_id_receta NUMBER(7) NOT NULL,
    banco_id_banco   NUMBER(2),
    CONSTRAINT pk_pago PRIMARY KEY ( id_boleta ),
    CONSTRAINT fk_pago_banco FOREIGN KEY ( banco_id_banco ) REFERENCES banco ( id_banco ),
    CONSTRAINT fk_pago_receta FOREIGN KEY ( receta_id_receta ) REFERENCES receta ( id_receta )
);

-- tabla intermedia que relaciona recetas con medicamentos, dosis y vía de administración
CREATE TABLE receta_medicamento (
    receta_id_receta      NUMBER(7) NOT NULL,
    medicamento_id_med    NUMBER(7) NOT NULL,
    dosis_id_dosis        INTEGER NOT NULL,
    via_admin_id_tipo_via NUMBER(3) NOT NULL,
    CONSTRAINT pk_receta_medicamento PRIMARY KEY ( receta_id_receta, medicamento_id_med ),
    CONSTRAINT fk_receta_medicamento_dosis FOREIGN KEY ( dosis_id_dosis ) REFERENCES dosis ( id_dosis ),
    CONSTRAINT fk_rm_med FOREIGN KEY ( medicamento_id_med ) REFERENCES medicamento ( id_medicamento ),
    CONSTRAINT fk_receta_medicamento_receta FOREIGN KEY ( receta_id_receta ) REFERENCES receta ( id_receta ),
    CONSTRAINT fk_rm_via FOREIGN KEY ( via_admin_id_tipo_via ) REFERENCES via_admin ( id_tipo_via ) 
);

-- ALTER tables con las reglas adicionales del caso 2:

--agregar la columna primero
ALTER TABLE medicamento
ADD precio_unitario NUMBER(9);

-- modificarla para que sea not null
ALTER TABLE medicamento
MODIFY precio_unitario NOT NULL;

--agregar la restricción
ALTER TABLE medicamento
ADD CONSTRAINT ck_precio_unitario CHECK (precio_unitario BETWEEN 1000 AND 2000000);

ALTER TABLE pago
ADD metodo_pago VARCHAR(25);

ALTER TABLE pago
MODIFY metodo_pago NOT NULL;

ALTER TABLE pago
ADD CONSTRAINT ck_metodo_pago CHECK (metodo_pago IN ('EFECTIVO', 'TARJETA', 'TRANSFERENCIA'));

