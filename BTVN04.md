Để giải quyết bài toán này, cần lưu ý các điểm sau:

    Số lượng Trigger: Cần 02 Trigger (một cho INSERT và một cho UPDATE).

    Thời điểm (Timing): Sử dụng BEFORE.cần kiểm tra điều kiện trước khi dữ liệu được ghi vào bảng. Nếu vi phạm, ta sẽ phát tín hiệu lỗi để ngăn chặn hành động.

    Mệnh đề WHERE xử lý ngoại lệ:

        Ngoại lệ 1 (Cancelled): Chỉ kiểm tra trùng lặp với các ca khám có status != 'Cancelled'.

        Ngoại lệ 2 (Chính nó): Trong trường hợp UPDATE, phải loại trừ dòng dữ liệu đang được cập nhật dựa trên appointment_id (appointment_id != NEW.appointment_id).