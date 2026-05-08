USE RikkeiClinicDB;

DELIMITER //

-- Trigger cho thao tác INSERT
CREATE TRIGGER trg_CheckAppointmentConflict_Insert
BEFORE INSERT ON Appointments
FOR EACH ROW
BEGIN
    DECLARE conflict_count INT;

    SELECT COUNT(*) INTO conflict_count
    FROM Appointments
    WHERE doctor_id = NEW.doctor_id 
      AND appointment_date = NEW.appointment_date
      AND status != 'Cancelled'; -- Ngoại lệ 1: Bỏ qua các ca đã hủy

    IF conflict_count > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Bác sĩ đã có lịch hẹn vào khung giờ này';
    END IF;
END //
DELIMITER;

DELIMITER //
-- Trigger cho thao tác UPDATE
CREATE TRIGGER trg_CheckAppointmentConflict_Update
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN
    DECLARE conflict_count INT;

    SELECT COUNT(*) INTO conflict_count
    FROM Appointments
    WHERE doctor_id = NEW.doctor_id 
      AND appointment_date = NEW.appointment_date
      AND status != 'Cancelled'   -- Ngoại lệ 1
      AND appointment_id != NEW.appointment_id; -- Ngoại lệ 2: Không tự check với chính mình

    IF conflict_count > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Bác sĩ đã có lịch hẹn vào khung giờ này';
    END IF;
END //

DELIMITER ;

-- Kịch bản 1: Lịch mới vào khung giờ trống (Thành công)
INSERT INTO Appointments (appointment_id, patient_id, doctor_id, appointment_date, status) 
VALUES (201, 3, 102, '2026-06-15 15:00:00', 'Pending');

-- Kịch bản 2: Trùng với ca 'Pending' (Bị chặn)
INSERT INTO Appointments (appointment_id, patient_id, doctor_id, appointment_date, status) 
VALUES (202, 2, 101, '2026-06-10 08:30:00', 'Pending');

-- Kịch bản 3: Trùng với ca 'Cancelled' (Thành công)
INSERT INTO Appointments (appointment_id, patient_id, doctor_id, appointment_date, status) 
VALUES (203, 1, 101, '2026-05-02 10:00:00', 'Pending');

-- Kịch bản 4: Cập nhật trạng thái chính ca đó (Thành công)
UPDATE Appointments 
SET status = 'Completed' 
WHERE appointment_id = 104;
