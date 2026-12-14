CREATE TABLE AUDITORIA_SISMOS (
    id_auditoria SERIAL PRIMARY KEY,
    id_sismo INT,
    accion VARCHAR(10),
    magnitud_anterior NUMERIC(4,1),
    magnitud_nueva NUMERIC(4,1),
    lugar_anterior VARCHAR(100),
    usuario VARCHAR(50),
    fecha_hora TIMESTAMP DEFAULT NOW()
);

CREATE OR REPLACE FUNCTION fn_auditoria_sismos()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO AUDITORIA_SISMOS (id_sismo, accion, magnitud_nueva, lugar_anterior, usuario, fecha_hora)
        VALUES (NEW.id_sismo, 'INSERT', NEW.magnitud, NEW.lugar, CURRENT_USER, NOW());
        RETURN NEW;
    ELSIF TG_OP = 'UPDATE' THEN
        INSERT INTO AUDITORIA_SISMOS (id_sismo, accion, magnitud_anterior, magnitud_nueva, usuario, fecha_hora)
        VALUES (OLD.id_sismo, 'UPDATE', OLD.magnitud, NEW.magnitud, CURRENT_USER, NOW());
        RETURN NEW;
    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO AUDITORIA_SISMOS (id_sismo, accion, magnitud_anterior, lugar_anterior, usuario, fecha_hora)
        VALUES (OLD.id_sismo, 'DELETE', OLD.magnitud, OLD.lugar, CURRENT_USER, NOW());
        RETURN OLD;
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_sismo_insert
AFTER INSERT ON SISMO
FOR EACH ROW EXECUTE FUNCTION fn_auditoria_sismos();

CREATE TRIGGER trg_sismo_update
AFTER UPDATE ON SISMO
FOR EACH ROW EXECUTE FUNCTION fn_auditoria_sismos();

CREATE TRIGGER trg_sismo_delete
AFTER DELETE ON SISMO
FOR EACH ROW EXECUTE FUNCTION fn_auditoria_sismos();