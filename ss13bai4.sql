 use rikkeiclinicdb;
DELIMITER //

CREATE TRIGGER PreventDoubleBooking_Insert
BEFORE INSERT ON Appointments
FOR EACH ROW
BEGIN
    DECLARE booking_count INT;

   
    SELECT COUNT(*) INTO booking_count
    FROM Appointments
    WHERE doctor_id = NEW.doctor_id
      AND appointment_date = NEW.appointment_date
      AND status <> 'Cancelled';

    IF booking_count > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Bác sĩ đã có lịch hẹn vào khung giờ này';
    END IF;
END //

DELIMITER ;
DELIMITER //

CREATE TRIGGER PreventDoubleBooking_Update
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN
    DECLARE booking_count INT;

   
    SELECT COUNT(*) INTO booking_count
    FROM Appointments
    WHERE doctor_id = NEW.doctor_id
      AND appointment_date = NEW.appointment_date
      AND status <> 'Cancelled'
      AND appointment_id <> NEW.appointment_id;

    IF booking_count > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Bác sĩ đã có lịch hẹn vào khung giờ này';
    END IF;
END //

DELIMITER ;

INSERT INTO Appointments (doctor_id, patient_id, appointment_date, status)
VALUES (1, 101, '2026-10-10 08:00:00', 'Pending');


INSERT INTO Appointments (doctor_id, patient_id, appointment_date, status)
VALUES (1, 102, '2026-10-10 08:00:00', 'Pending');


INSERT INTO Appointments (doctor_id, patient_id, appointment_date, status)
VALUES (1, 103, '2026-10-10 09:00:00', 'Pending');


UPDATE Appointments 
SET status = 'Completed' 
WHERE appointment_id = (SELECT appointment_id FROM (SELECT MIN(appointment_id) as appointment_id FROM Appointments WHERE doctor_id = 1 AND appointment_date = '2026-10-10 08:00:00') as t);