-- PHẦN A: KIỂM TRA LỖI CỦA TRIGGER CŨ
-- 1. Thử cập nhật một lịch khám từ 'Pending' sang 'Completed'
-- Với Trigger cũ, lệnh này sẽ bị lỗi dù đây là thao tác hợp lệ.
UPDATE Appointments 
SET status = 'Completed' 
WHERE appointment_id = 104;
-- Giải thích: 
-- Phải dùng đối tượng OLD vì chúng ta cần kiểm tra trạng thái "hiện tại" của bản ghi 
-- trước khi nó bị thay đổi. Nếu trạng thái cũ đã là 'Completed' thì mới chặn.
-- PHẦN B: SỬA CHỮA MÃ NGUỒN
-- 1. Xóa Trigger lỗi logic cũ
DROP TRIGGER IF EXISTS PreventStatusRevert;
-- 2. Tạo lại Trigger mới với logic chuẩn
DELIMITER //
CREATE TRIGGER PreventStatusRevert
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN
    -- Logic đúng: Nếu trạng thái cũ (OLD) là 'Completed' thì không cho sửa bất cứ gì
    IF OLD.status = 'Completed' THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Lỗi: Lịch khám đã hoàn thành (Completed), không thể chỉnh sửa dữ liệu!';
    END IF;
END //

DELIMITER ;
-- KIỂM TRA SAU KHI SỬA
-- Bây giờ bạn có thể chạy lại lệnh này thành công:
-- UPDATE Appointments SET status = 'Completed' WHERE appointment_id = 104;