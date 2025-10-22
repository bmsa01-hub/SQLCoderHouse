
#####################################
# Script Creación de Usuarios #
#####################################

USE TOPRUNNERS;

# 1.1 Usuario Administrador

CREATE USER 'toprunners_admin@localhost' IDENTIFIED BY 'TopRunners1234++++';
GRANT ALL PRIVILEGES ON toprunners.* TO 'toprunners_admin@localhost';

# 1.2 Usuario Gestor Tablas de Comisiones

ALTER USER 'toprunners_gestor@localhost' IDENTIFIED BY 'TopRunners1234++++';
GRANT SELECT ON toprunners.comision TO 'toprunners_gestor@localhost';
GRANT SELECT ON toprunners.incentivos TO 'toprunners_gestor@localhost';
GRANT INSERT ON toprunners.comision TO 'toprunners_gestor@localhost';
GRANT UPDATE ON toprunners.comision TO 'toprunners_gestor@localhost';
GRANT INSERT ON toprunners.incentivos TO 'toprunners_gestor@localhost';
GRANT UPDATE ON toprunners.incentivos TO 'toprunners_gestor@localhost';

# 1.3 Usuario Consulta de Vistas

ALTER USER 'toprunners_vistas@localhost' IDENTIFIED BY 'TopRunners1234++++';
GRANT SELECT ON toprunners.clas_prod TO 'toprunners_vistas@localhost';
GRANT SELECT ON toprunners.productos TO 'toprunners_vistas@localhost';
GRANT SELECT ON toprunners.vended TO 'toprunners_vistas@localhost';
GRANT SELECT ON toprunners.local TO 'toprunners_vistas@localhost';
GRANT SELECT ON toprunners.clientes TO 'toprunners_vistas@localhost';
GRANT SELECT ON toprunners.comision TO 'toprunners_vistas@localhost';
GRANT SELECT ON toprunners.incentivos TO 'toprunners_vistas@localhost';
GRANT SELECT ON toprunners.fpago TO 'toprunners_vistas@localhost';
GRANT SELECT ON toprunners.fact_res TO 'toprunners_vistas@localhost';
GRANT SELECT ON toprunners.fact_det TO 'toprunners_vistas@localhost';
GRANT SELECT ON toprunners.ranking_per TO 'toprunners_vistas@localhost';
GRANT SELECT ON toprunners.comis_per TO 'toprunners_vistas@localhost';
GRANT SELECT ON toprunners.incent_per TO 'toprunners_vistas@localhost';
GRANT SELECT ON toprunners.VW_Comisiones_a_Pagar TO 'toprunners_vistas@localhost';
GRANT SELECT ON toprunners.VW_TotalVtas_Semestral_x_mes TO 'toprunners_vistas@localhost';
GRANT SELECT ON toprunners.VW_ComisionMedia_Junio2025  TO 'toprunners_vistas@localhost';
GRANT SELECT ON toprunners.VW_Comparativo_Vtas_Todos_Locales_EneFeb  TO 'toprunners_vistas@localhost';
GRANT SELECT ON toprunners.VW_TotalVtas_y_PromUnid_Semestral TO 'toprunners_vistas@localhost';
GRANT SELECT ON toprunners.VW_AtPostVenta_x_Vendedor TO 'toprunners_vistas@localhost';
GRANT SELECT ON toprunners.VW_Cant_Clientes_x_Vendedor TO 'toprunners_vistas@localhost';
GRANT SELECT ON toprunners.VW_TotalVtas_x_ClasProductos TO 'toprunners_vistas@localhost';
GRANT SELECT ON toprunners.VW_Ventas_x_FormaPago TO 'toprunners_vistas@localhost';
GRANT SELECT ON toprunners.VW_Clientes_Recurrentes TO 'toprunners_vistas@localhost';
GRANT SELECT ON toprunners.VW_Ranking_Ventas_x_Local TO 'toprunners_vistas@localhost';
