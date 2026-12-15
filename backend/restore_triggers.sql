-- Restore compatibility triggers (rebuilt cleanly from db.sql)
-- These sync legacy/new paired columns (header_id<->idp_header_id,
-- cl_id<->cl_header_id, manager_id from supervisor, etc.). The app
-- relies on them; they were lost when the corrupted dump was imported.

DROP TRIGGER IF EXISTS `trg_cl_approvals_bi_headerid_from_clid`;
DELIMITER $$
CREATE TRIGGER `trg_cl_approvals_bi_headerid_from_clid` BEFORE INSERT ON `cl_approvals` FOR EACH ROW BEGIN
  IF (NEW.cl_header_id IS NULL OR NEW.cl_header_id = 0) AND NEW.cl_id IS NOT NULL THEN
    SET NEW.cl_header_id = NEW.cl_id;
  END IF;

  IF (NEW.cl_id IS NULL OR NEW.cl_id = 0) AND NEW.cl_header_id IS NOT NULL THEN
    SET NEW.cl_id = NEW.cl_header_id;
  END IF;
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS `trg_cl_approvals_bu_headerid_from_clid`;
DELIMITER $$
CREATE TRIGGER `trg_cl_approvals_bu_headerid_from_clid` BEFORE UPDATE ON `cl_approvals` FOR EACH ROW BEGIN
  IF (NEW.cl_header_id IS NULL OR NEW.cl_header_id = 0) AND NEW.cl_id IS NOT NULL THEN
    SET NEW.cl_header_id = NEW.cl_id;
  END IF;

  IF (NEW.cl_id IS NULL OR NEW.cl_id = 0) AND NEW.cl_header_id IS NOT NULL THEN
    SET NEW.cl_id = NEW.cl_header_id;
  END IF;
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS `trg_cl_headers_bi_manager_from_supervisor`;
DELIMITER $$
CREATE TRIGGER `trg_cl_headers_bi_manager_from_supervisor` BEFORE INSERT ON `cl_headers` FOR EACH ROW BEGIN
  IF NEW.manager_id IS NULL AND NEW.supervisor_id IS NOT NULL THEN
    SET NEW.manager_id = NEW.supervisor_id;
  END IF;
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS `trg_cl_headers_bu_manager_from_supervisor`;
DELIMITER $$
CREATE TRIGGER `trg_cl_headers_bu_manager_from_supervisor` BEFORE UPDATE ON `cl_headers` FOR EACH ROW BEGIN
  IF NEW.supervisor_id IS NOT NULL AND (NEW.manager_id IS NULL OR NEW.manager_id <> NEW.supervisor_id) THEN
    SET NEW.manager_id = NEW.supervisor_id;
  END IF;
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS `trg_cl_items_bi_clid_from_header`;
DELIMITER $$
CREATE TRIGGER `trg_cl_items_bi_clid_from_header` BEFORE INSERT ON `cl_items` FOR EACH ROW BEGIN
  IF (NEW.cl_id IS NULL OR NEW.cl_id = 0) AND NEW.cl_header_id IS NOT NULL THEN
    SET NEW.cl_id = NEW.cl_header_id;
  END IF;
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS `trg_cl_items_bu_clid_from_header`;
DELIMITER $$
CREATE TRIGGER `trg_cl_items_bu_clid_from_header` BEFORE UPDATE ON `cl_items` FOR EACH ROW BEGIN
  IF NEW.cl_header_id IS NOT NULL AND (NEW.cl_id IS NULL OR NEW.cl_id <> NEW.cl_header_id) THEN
    SET NEW.cl_id = NEW.cl_header_id;
  END IF;
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS `trg_idp_items_bi_sync_header_ids`;
DELIMITER $$
CREATE TRIGGER `trg_idp_items_bi_sync_header_ids` BEFORE INSERT ON `idp_items` FOR EACH ROW BEGIN
  IF (NEW.idp_header_id IS NULL OR NEW.idp_header_id = 0) AND NEW.header_id IS NOT NULL THEN
    SET NEW.idp_header_id = NEW.header_id;
  END IF;

  IF (NEW.header_id IS NULL OR NEW.header_id = 0) AND NEW.idp_header_id IS NOT NULL THEN
    SET NEW.header_id = NEW.idp_header_id;
  END IF;
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS `trg_idp_items_bu_sync_header_ids`;
DELIMITER $$
CREATE TRIGGER `trg_idp_items_bu_sync_header_ids` BEFORE UPDATE ON `idp_items` FOR EACH ROW BEGIN
  IF (NEW.idp_header_id IS NULL OR NEW.idp_header_id = 0) AND NEW.header_id IS NOT NULL THEN
    SET NEW.idp_header_id = NEW.header_id;
  END IF;

  IF (NEW.header_id IS NULL OR NEW.header_id = 0) AND NEW.idp_header_id IS NOT NULL THEN
    SET NEW.header_id = NEW.idp_header_id;
  END IF;
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS `positions_bi_sync_compat`;
DELIMITER $$
CREATE TRIGGER `positions_bi_sync_compat` BEFORE INSERT ON `positions` FOR EACH ROW BEGIN
  IF NEW.title IS NULL OR NEW.title = '' THEN
    SET NEW.title = NEW.name;
  END IF;

  IF NEW.name IS NULL OR NEW.name = '' THEN
    SET NEW.name = NEW.title;
  END IF;
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS `positions_bu_sync_compat`;
DELIMITER $$
CREATE TRIGGER `positions_bu_sync_compat` BEFORE UPDATE ON `positions` FOR EACH ROW BEGIN
  IF NEW.title IS NULL OR NEW.title = '' THEN
    SET NEW.title = NEW.name;
  END IF;

  IF NEW.name IS NULL OR NEW.name = '' THEN
    SET NEW.name = NEW.title;
  END IF;
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS `users_bi_sync_compat`;
DELIMITER $$
CREATE TRIGGER `users_bi_sync_compat` BEFORE INSERT ON `users` FOR EACH ROW BEGIN

  IF NEW.employee_id IS NULL OR NEW.employee_id = '' THEN
    SET NEW.employee_id = NEW.employee_no;
  END IF;

  IF NEW.name IS NULL OR NEW.name = '' THEN
    SET NEW.name = TRIM(CONCAT(IFNULL(NEW.first_name,''), ' ', IFNULL(NEW.last_name,'')));
  END IF;
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS `users_bu_sync_compat`;
DELIMITER $$
CREATE TRIGGER `users_bu_sync_compat` BEFORE UPDATE ON `users` FOR EACH ROW BEGIN
  IF NOT (NEW.employee_no <=> OLD.employee_no) THEN
    IF NEW.employee_id IS NULL OR NEW.employee_id = '' OR NEW.employee_id = OLD.employee_no THEN
      SET NEW.employee_id = NEW.employee_no;
    END IF;
  END IF;

  IF (NOT (NEW.first_name <=> OLD.first_name)) OR (NOT (NEW.last_name <=> OLD.last_name)) THEN
    IF NEW.name IS NULL OR NEW.name = ''
       OR NEW.name = TRIM(CONCAT(IFNULL(OLD.first_name,''), ' ', IFNULL(OLD.last_name,'')))
    THEN
      SET NEW.name = TRIM(CONCAT(IFNULL(NEW.first_name,''), ' ', IFNULL(NEW.last_name,'')));
    END IF;
  END IF;
END$$
DELIMITER ;
