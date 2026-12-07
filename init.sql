USE test_db;

DELIMITER $$

CREATE PROCEDURE generate_test_data()
BEGIN
    DECLARE t INT DEFAULT 1;
    DECLARE c INT DEFAULT 1;
    DECLARE r INT DEFAULT 1;
    DECLARE col_defs TEXT;
    DECLARE col_names TEXT;
    DECLARE col_vals TEXT;

    WHILE t <= 200 DO
        SET col_defs = '';
        SET col_names = '';
        SET c = 1;

        WHILE c <= 50 DO
            SET col_defs = CONCAT(col_defs, IF(c > 1, ', ', ''), 'col_', c, ' VARCHAR(8)');
            SET col_names = CONCAT(col_names, IF(c > 1, ', ', ''), 'col_', c);
            SET c = c + 1;
        END WHILE;

        SET @create_sql = CONCAT('CREATE TABLE table_', t, ' (id INT AUTO_INCREMENT PRIMARY KEY, ', col_defs, ');');
        PREPARE stmt FROM @create_sql;
        EXECUTE stmt;
        DEALLOCATE PREPARE stmt;

        SET r = 1;
        WHILE r <= 10 DO
            SET col_vals = '';
            SET c = 1;
            WHILE c <= 50 DO
                SET col_vals = CONCAT(col_vals, IF(c > 1, ', ', ''), 'SUBSTRING(MD5(RAND()), 1, FLOOR(4 + RAND() * 5))');
                SET c = c + 1;
            END WHILE;

            SET @insert_sql = CONCAT('INSERT INTO table_', t, ' (', col_names, ') VALUES (', col_vals, ');');
            PREPARE stmt_ins FROM @insert_sql;
            EXECUTE stmt_ins;
            DEALLOCATE PREPARE stmt_ins;

            SET r = r + 1;
        END WHILE;

        SET t = t + 1;
    END WHILE;
END$$

DELIMITER ;

CALL generate_test_data();
DROP PROCEDURE generate_test_data();
