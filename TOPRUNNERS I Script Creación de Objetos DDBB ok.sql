
#####################################
# Script Creación de Objetos DD.BB. #
#####################################

CREATE SCHEMA TOPRUNNERS;
USE TOPRUNNERS;

# 1.1 Tablas Transaccionales

CREATE TABLE CLAS_PROD(
	id_clasif VARCHAR(10) NOT NULL PRIMARY KEY,
	desc_clas VARCHAR(50) NOT NULL);

CREATE TABLE VENDED(
	id_vend INT NOT NULL PRIMARY KEY,
	nombre VARCHAR(100) NOT NULL,
	id_local INT NOT NULL);

CREATE TABLE CLIENTES(
	id_cliente INT NOT NULL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    doc_id INT NOT NULL,
    f_nac DATE,
    correo VARCHAR(100));

CREATE TABLE LOCAL(
	id_local INT NOT NULL PRIMARY KEY AUTO_INCREMENT,
	direccion VARCHAR(50) NOT NULL);

CREATE TABLE PRODUCTOS(
	id_prod VARCHAR(10) NOT NULL PRIMARY KEY,
	desc_prod VARCHAR(100) NOT NULL,
	precio DECIMAL(12,2) NOT NULL,
	id_clasif VARCHAR(10) NOT NULL);

CREATE TABLE FPAGO(
	id_fpago INT NOT NULL PRIMARY KEY AUTO_INCREMENT,
	descripcion VARCHAR(50) NOT NULL);

CREATE TABLE COMISION(
	id_comis INT NOT NULL PRIMARY KEY,
	descripcion VARCHAR(50) NOT NULL,
	fecha_vig DATE NOT NULL,
	porc DECIMAL(3,2) NOT NULL);

CREATE TABLE INCENTIVOS(
	id_incent INT NOT NULL PRIMARY KEY,
	fecha_vig DATE NOT NULL,
	puesto_loc INT NOT NULL,
	porc DECIMAL(3,2) NOT NULL);

CREATE TABLE FACT_DET(
	id_cod INT NOT NULL PRIMARY KEY, 
    id_fact INT NOT NULL,
	id_prod VARCHAR(10) NOT NULL,
	cantidad DECIMAL(5,0) NOT NULL,
	precio DECIMAL(12,2) NOT NULL,
	subtotal DECIMAL(12,2) NOT NULL,
	promo DECIMAL(4,2));

CREATE TABLE FACT_RES(
	id_fact INT NOT NULL PRIMARY KEY,
	fecha_vta DATE NOT NULL,
	id_cliente INT NOT NULL,
	id_local INT NOT NULL,
	id_fpago INT NOT NULL,
	id_vend INT NOT NULL,
	total DECIMAL(12,2) NOT NULL,
	comentarios VARCHAR(255));
    
CREATE TABLE RANKING_PER(
	id_inc INT NOT NULL,
	fecha_corte DATE NOT NULL,
    id_local INT NOT NULL,
	tot_ventas DECIMAL(12,2) NULL,
	id_incent INT NULL,
	primary key (id_local, fecha_corte));

CREATE TABLE INCENT_PER(
	id_result INT NOT NULL,
	periodo DATE NOT NULL,
	id_vend INT NOT NULL,
	tot_fact DECIMAL(12,2) NULL,
    id_incent INT NULL,
    porc DECIMAL(3,2) NULL,
	primary key (id_result, periodo));

CREATE TABLE COMIS_PER(
	id_result INT NOT NULL,
	periodo DATE NOT NULL,
	id_vend INT NOT NULL,
	tot_fact DECIMAL(12,2) NULL,
    id_comis INT NULL,
    porc DECIMAL(3,2) NULL,
	primary key (id_result, periodo));

# 1.2 Tablas de Auditoría

CREATE TABLE AUDITORIA_COMISION(
	id_comis INT NOT NULL,
	porc DECIMAL(3,2) NOT NULL,
	fecha_vig DATE NOT NULL,
	usuario VARCHAR(20) NOT NULL);

CREATE TABLE AUDITORIA_INCENTIVOS(
    id_incent INT NOT NULL,
	fecha_vig DATE NOT NULL,
	puesto_loc INT NOT NULL,
	porc DECIMAL(3,2) NOT NULL,
	usuario VARCHAR(20) NOT NULL);

ALTER TABLE VENDED ADD CONSTRAINT fk_id_local_0
	FOREIGN KEY (id_local) REFERENCES LOCAL (id_local);

ALTER TABLE PRODUCTOS ADD CONSTRAINT fk_id_clasif
	FOREIGN KEY (id_clasif) REFERENCES CLAS_PROD (id_clasif);

ALTER TABLE FACT_RES ADD CONSTRAINT fk_id_cliente
	FOREIGN KEY (id_cliente) REFERENCES CLIENTES (id_cliente);

ALTER TABLE FACT_RES ADD CONSTRAINT fk_id_local_1
	FOREIGN KEY (id_local) REFERENCES LOCAL (id_local);

ALTER TABLE FACT_RES ADD CONSTRAINT fk_id_fpago
	FOREIGN KEY (id_fpago) REFERENCES fpago (id_fpago);

ALTER TABLE FACT_RES ADD CONSTRAINT fk_id_vend
	FOREIGN KEY (id_vend) REFERENCES VENDED (id_vend);

ALTER TABLE FACT_DET ADD CONSTRAINT fk_id_fact
	FOREIGN KEY (id_fact) REFERENCES FACT_RES (id_fact);
    
ALTER TABLE FACT_DET ADD CONSTRAINT fk_id_prod
	FOREIGN KEY (id_prod) REFERENCES PRODUCTOS (id_prod);
    
ALTER TABLE RANKING_PER ADD CONSTRAINT fk_id_local_2
	FOREIGN KEY (id_local) REFERENCES LOCAL (id_local);

ALTER TABLE RANKING_PER ADD CONSTRAINT fk_id_incent
	FOREIGN KEY (id_incent) REFERENCES INCENTIVOS (id_incent);

ALTER TABLE INCENT_PER ADD CONSTRAINT fk_id_vend_2
	FOREIGN KEY (id_vend) REFERENCES VENDED (id_vend);  

ALTER TABLE INCENT_PER ADD CONSTRAINT fk_id_incent_1
	FOREIGN KEY (id_incent) REFERENCES INCENTIVOS (id_incent);

ALTER TABLE COMIS_PER ADD CONSTRAINT fk_id_vend_1
	FOREIGN KEY (id_vend) REFERENCES VENDED (id_vend);

ALTER TABLE COMIS_PER ADD CONSTRAINT fk_id_comis_1
	FOREIGN KEY (id_comis) REFERENCES COMISION (id_comis);

ALTER TABLE AUDITORIA_COMISION ADD CONSTRAINT fk_id_comis_2
	FOREIGN KEY (id_comis) REFERENCES COMISION (id_comis);

ALTER TABLE AUDITORIA_INCENTIVOS ADD CONSTRAINT fk_id_incent_2
	FOREIGN KEY (id_incent) REFERENCES INCENTIVOS (id_incent);
    
# 2 Alta de Triggers

DELIMITER //
CREATE TRIGGER auditoria_incentivos
AFTER INSERT ON incentivos
FOR EACH ROW
begin
	INSERT INTO auditoria_incentivos(id_incent, fecha_vig, puesto_loc, porc, usuario)
	VALUES(NEW.id_incent,NEW.fecha_vig,NEW.puesto_loc, NEW.porc,current_user); 
    end //
DELIMITER //

DELIMITER //
CREATE TRIGGER auditoria_alter_inc
AFTER UPDATE ON incentivos
FOR EACH ROW
begin
	INSERT INTO auditoria_incentivos(id_incent, fecha_vig, puesto_loc, porc, usuario)
	VALUES (OLD.id_incent, OLD.fecha_vig, OLD.puesto_loc, OLD.porc,current_user); 
    end //
DELIMITER //

DELIMITER //
CREATE TRIGGER auditoria_comision
AFTER INSERT ON comision
FOR EACH ROW
begin
	INSERT INTO auditoria_comision(id_comis, porc, fecha_vig, usuario)
	VALUES(NEW.id_comis,NEW.porc,NEW.fecha_vig,current_user); 
    end //
DELIMITER //

DELIMITER //
CREATE TRIGGER auditoria_alter_com
AFTER UPDATE ON comision
FOR EACH ROW
begin
	INSERT INTO auditoria_comision(id_comis, porc, fecha_vig, usuario)
	VALUES(OLD.id_comis,OLD.porc,OLD.fecha_vig,current_user); 
    end //
DELIMITER //

# 3 Funciones

DELIMITER //
CREATE FUNCTION F000_Obtener_periodo_fin(fecha_t001 date)
RETURNS date
NO SQL
BEGIN
DECLARE fecha_corte date;
SET @fecha_corte = DATE_SUB(fecha_t001, INTERVAL 1 DAY);
RETURN @fecha_corte;
END;
//

DELIMITER //
CREATE FUNCTION F001_suma_TotVentas_SinRk (v_mes_fact INT)
RETURNS DECIMAL (12,2)
reads sql data
BEGIN
DECLARE tot_vendido DECIMAL(12,2);
DECLARE fecha_corte DATE;
SET tot_vendido = (SELECT MAX(a.tot_ventas)
			FROM ranking_per a 
			WHERE MONTH(a.fecha_corte) = v_mes_fact and id_incent = 0);
RETURN tot_vendido;
END;
//

DELIMITER //
CREATE FUNCTION F002_suma_TotVentasxlocal (local_t001 INT, Mes_t001 INT)
RETURNS decimal(12,2)
    READS SQL DATA
BEGIN
DECLARE v_tot_ventas DECIMAL(12,2);
SET v_tot_ventas = (SELECT SUM(a.total)
			FROM fact_res a 
			WHERE a.id_local = local_t001
            and MONTH(a.fecha_vta) = Mes_t001);
RETURN v_tot_ventas;
END;
//

DELIMITER //
CREATE FUNCTION F003_suma_TotVentasxempleado (emp_t001 INT, Mes_t001 INT)
RETURNS decimal(12,2)
    READS SQL DATA
BEGIN
DECLARE v_tot_ventas DECIMAL(12,2);
SET v_tot_ventas = (SELECT SUM(a.total)
			FROM fact_res a 
			WHERE a.id_vend = emp_t001
            and MONTH(a.fecha_vta) = Mes_t001);
RETURN v_tot_ventas;
END;
//

DELIMITER //
CREATE FUNCTION F004_Incentivoxempleado(emp_t001 INT, Mes_t001 INT) 
RETURNS INT
    READS SQL DATA
BEGIN
DECLARE v_incentivo INT;
SET v_incentivo = (SELECT a.id_incent
			FROM ranking_per a
            INNER JOIN vended c ON a.id_local = c.id_local 
			WHERE c.id_vend = emp_t001
            and MONTH(a.fecha_corte) = Mes_t001);
RETURN v_incentivo;
END
//

# 4 Store Procedures

DELIMITER //
    CREATE PROCEDURE Carga_Tabla_Ranking_Ventas_bucle(
    IN v_fecha_corte date
    )
    BEGIN
    DECLARE v_id_inc INT;
    DECLARE v_id_incent INT;
    DECLARE v_id_local INT;
    DECLARE v_tot_ventas DECIMAL(12,2);
    DECLARE v_mes_fact INT;
    DECLARE v_q_local INT;
    DECLARE v_local_inc INT;
    DECLARE v_vtas_inc INT;
    
    select F000_Obtener_periodo_fin(v_fecha_corte) into v_fecha_corte;
    set v_mes_fact = MONTH(v_fecha_corte);
    set v_id_inc = 0;
    set v_id_incent = 0;
    set v_id_local = 0;
    set v_q_local = 5;
        
    bucle: LOOP
    
    set v_id_local = v_id_local + 1;
    
    if v_id_local > v_q_local then
	   leave bucle;
    end if;
    
    set v_id_inc = v_id_inc + 1; 
	set v_tot_ventas = (select F002_suma_TotVentasxlocal(v_id_local,v_mes_fact));
	
    START transaction;
	
    INSERT INTO ranking_per (id_inc, fecha_corte, id_local, tot_ventas, id_incent)
	VALUES (v_id_inc, v_fecha_corte, v_id_local, v_tot_ventas, v_id_incent);
	
    COMMIT;
    
    end loop;
	
    END //
    DELIMITER ;

DELIMITER //
    CREATE PROCEDURE Carga_Tabla_Ranking_Ventas_Com(
    IN v_fecha_corte date
    )
    BEGIN
    DECLARE v_mes_fact INT;
    DECLARE v_id_inc INT;
	DECLARE v_id_inc_tope INT;
            
	select F000_Obtener_periodo_fin(v_fecha_corte) into v_fecha_corte;
    set v_mes_fact = MONTH(v_fecha_corte);
    set v_id_inc = 1;
    set v_id_inc_tope = 3;

    bucle: LOOP
      
    if v_id_inc > v_id_inc_tope then
	   leave bucle;
    end if;
    
    set sql_safe_updates = 0;
	
    START TRANSACTION;
    
    UPDATE ranking_per set id_incent = v_id_inc
    where tot_ventas = (select F001_suma_TotVentas_SinRk(v_mes_fact));

	COMMIT;

	set v_id_inc = v_id_inc + 1;
    
	end loop;
     
    END //
    DELIMITER //
    
    DELIMITER //
    CREATE PROCEDURE Carga_Tabla_ComxEmp(
    IN v_fecha_corte date
    )
    BEGIN
    DECLARE v_id_result INT;
    DECLARE v_id_vend INT;
    DECLARE v_tot_vendido DECIMAL(12,2);
    DECLARE v_mes_vta INT;
    DECLARE v_ult_emp INT;
    DECLARE v_incent INT;
    DECLARE v_porc_inc INT;
    DECLARE v_id_comis INT;
    DECLARE v_porc_com DECIMAL(3,2);
    
    select F000_Obtener_periodo_fin(v_fecha_corte) into v_fecha_corte;
    set v_mes_vta = MONTH(v_fecha_corte);
    set v_id_result = 0;
    set v_id_vend = 0;
    set v_ult_emp = 26;
        
    bucle: LOOP
    
    set v_id_vend = v_id_vend + 1;
      
    if v_id_vend = v_ult_emp then
	   leave bucle;
    end if;
    
	set v_id_result = v_id_result + 1;
    
    set v_tot_vendido = (select F003_suma_TotVentasxempleado(v_id_vend,v_mes_vta));
    
    if v_tot_vendido < 1000000.00 then
       set v_id_comis = 1;
    end if;
    
    if v_tot_vendido between 1000000.00 and 4999999.00 then
       set v_id_comis = 2;
	end if;
    
    if v_tot_vendido >= 5000000.00 then
       set v_id_comis = 3;
    end if;
	
    set v_porc_com = (select porc from comision where id_comis = v_id_comis);
    
    set v_incent = (select F004_Incentivoxempleado(v_id_vend,v_mes_vta));
    set v_porc_inc = (select porc from incentivos where id_incent = v_incent);
	
    START transaction;
    
    INSERT INTO incent_per (id_result, periodo, id_vend, tot_fact, id_incent, porc)
	VALUES (v_id_result,v_fecha_corte,v_id_vend,v_tot_vendido,v_incent,v_porc_inc);
    
    INSERT INTO comis_per (id_result, periodo, id_vend, tot_fact, id_comis, porc)
	VALUES (v_id_result,v_fecha_corte,v_id_vend,v_tot_vendido,v_id_comis,v_porc_com);
    
    COMMIT;
    
    end loop;
	
    END //
    DELIMITER ;
    
    DELIMITER //
    CREATE PROCEDURE Carga_Proceso_Comisiones(
    IN v_fecha_corte date
    )
    BEGIN
    
    call Carga_Tabla_Ranking_Ventas_bucle(v_fecha_corte);
    call Carga_Tabla_Ranking_Ventas_Com(v_fecha_corte);
    call Carga_Tabla_ComxEmp(v_fecha_corte);
    
    END //
    DELIMITER ;
    
    # 5 Creación de Vistas
    
    # 5.1 Vistas Objetivo 1
    # Sistematizar los datos referidos al pago de las comisiones al personal de ventas, para informar al área de nómina.

CREATE view VW_Comisiones_a_Pagar as
SELECT a.periodo AS Periodo_Ventas, a.id_vend as Nro_Vendedor, a.tot_fact as Total_Vendido, a.porc as Com_Ventas, ROUND(a.tot_fact*a.porc/100) as Pago_Comision, c.id_incent as Ranking_Local, c.porc as Incentivo_Local, ROUND(a.tot_fact*c.porc/100) as Pago_Incentivo
FROM comis_per a
INNER JOIN incent_per c ON c.id_vend = a.id_vend
WHERE YEAR(a.periodo) = 2025
AND a.periodo = c.periodo
order by a.periodo and a.id_vend ASC;

CREATE VIEW VW_ComisionMedia_Junio2025 AS
SELECT a.id_vend, b.nombre, SUM(a.total) as Ventas_ComMedia_Junio_2025
FROM  fact_res a
INNER JOIN vended b ON a.id_vend = b.id_vend
where a.fecha_vta BETWEEN '2025-06-01' AND '2025-06-30'
group by a.id_vend
HAVING SUM(a.total) > 1000000.00
order by Ventas_ComMedia_Junio_2025 DESC;

CREATE VIEW VW_TotalVtas_Semestral_x_mes AS
SELECT id_local, month(fecha_vta) as Mes, SUM(total) as Total_Ventas
FROM fact_res
where id_local = 5
GROUP BY month(fecha_vta);

CREATE VIEW VW_Comparativo_Vtas_Todos_Locales_EneFeb AS
SELECT a.id_local, SUM(a.total) as Total_Vtas_Enero, SUM(b.total) as Total_Vtas_Febrero, (SUM(b.total)-SUM(a.total)) as Diferencia
FROM  fact_res a
INNER JOIN fact_res b ON a.id_local = b.id_local
where month(a.fecha_vta) = 1
and month(b.fecha_vta) = 2
GROUP BY a.id_local;

# 5.2 Vistas Objetivo 2
# Información para el Area de Evaluación de Desempeño

CREATE VIEW VW_TotalVtas_y_PromUnid_Semestral AS 
SELECT a.id_vend as Identificacion, c.nombre as Nombre_Apellido, ROUND(AVG(b.cantidad),2) as Promedio_Unidades, SUM(a.total) as Total_Ventas
FROM  fact_res a
INNER JOIN fact_det b ON a.id_fact = b.id_fact
INNER JOIN vended c ON a.id_vend = c.id_vend
where a.fecha_vta BETWEEN '2025-01-01' and '2025-06-30'
GROUP BY Identificacion
order by SUM(a.total) DESC;

CREATE VIEW VW_AtPostVenta_x_Vendedor AS
SELECT a.id_vend as Identificacion, c.nombre as Nombre_Apellido, a.fecha_vta, a.comentarios as Atención_Postventa
FROM  fact_res a
INNER JOIN vended c ON a.id_vend = c.id_vend
where a.comentarios <> ''
ORDER BY a.fecha_vta ASC;

CREATE VIEW VW_Cant_Clientes_x_Vendedor AS
SELECT a.id_vend as Identificacion, c.nombre as Nombre_Apellido, MAX(a.id_cliente) as Clientes_Asistidos
FROM  fact_res a
INNER JOIN clientes b ON a.id_cliente = b.id_cliente
INNER JOIN vended c ON a.id_vend = c.id_vend
where a.fecha_vta BETWEEN '2025-01-01' and '2025-06-30'
group by a.id_vend
order by MAX(a.id_cliente) DESC;

# 5.3 Vistas Objetivo 3
# Obtener resultados consolidados para el departamento de Gestión y Presupuesto

CREATE VIEW VW_TotalVtas_x_ClasProductos AS
SELECT a.id_clasif as Cod_Clasificacion, a.desc_clas as Descripción, SUM(n.subtotal) as Total_Vendido
FROM clas_prod a
LEFT JOIN productos m ON a.id_clasif = m.id_clasif
LEFT JOIN fact_det n ON m.id_prod = n.id_prod
GROUP BY a.id_clasif
order by a.id_clasif asc;

CREATE VIEW VW_Ventas_x_FormaPago AS
SELECT a.id_fpago, b.descripcion as Medio_Pago, SUM(a.total) as Total_Transacción
FROM fact_res a
INNER JOIN fpago b ON a.id_fpago = b.id_fpago
WHERE a.fecha_vta > '2025-01-01'
GROUP BY b.id_fpago;

CREATE VIEW VW_Clientes_Recurrentes AS
SELECT a.id_cliente as Cod_Cliente, COUNT(a.id_fact) as Q_Compras, AVG(q.cantidad) as Q_Cant_Prod
FROM fact_res a
INNER JOIN fact_det q ON a.id_fact = q.id_fact
GROUP BY a.id_cliente
HAVING AVG(q.cantidad) > 3.0000;

CREATE VIEW VW_Ranking_Ventas_x_Local as
SELECT c.id_local as Cod_Local, c.direccion as Ubicacion, SUM(a.total) as Total_Facturado_2025, ROUND(AVG(a.total),2) as Promedio_Ventas, ROUND(AVG(d.cantidad),2) as Promedio_Prendas
FROM fact_res a
INNER JOIN local c ON a.id_local = c.id_local
INNER JOIN fact_det d ON a.id_fact = d.id_fact
Group by a.id_local;