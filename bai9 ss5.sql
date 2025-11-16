SELECT film_id, title, rating, length, rental_rate
FROM sakila.film
WHERE (rating = 'PG' OR rating = 'G')
AND length > 100
AND rental_rate >= 2.99
ORDER BY rental_rate DESC;

UPDATE sakila.film
SET rental_rate = rental_rate / 2
WHERE (rating = 'PG' OR rating = 'G')
AND length > 100
AND rental_rate >= 2.99;
/*
PHÂN TÍCH RỦI RO — HOÀN TÁC — CẢI TIẾN
1. RỦI RO LỚN NHẤT KHI UPDATE KHÔNG ĐÚNG WHERE:
   - Nếu chạy UPDATE mà quên mệnh đề WHERE, hoặc viết sai điều kiện,
     hệ thống sẽ cập nhật TẤT CẢ các bộ phim trong bảng film.
   - Điều này có thể khiến toàn bộ giá thuê bị giảm 50%, gây thiệt hại
     lớn về doanh thu, làm sai lệch các chiến dịch khuyến mãi và
     phá vỡ cấu trúc định giá của toàn bộ cửa hàng.
   - Hậu quả:
       • Mất doanh thu ngay lập tức.
       • Phát sinh lỗi định giá trên website/cửa hàng.
       • Ảnh hưởng đến báo cáo tài chính và kế hoạch marketing.
2. KẾ HOẠCH HOÀN TÁC (ROLLBACK PLAN)
   Nếu phát hiện sai sót sau khi chạy UPDATE ở Nhiệm vụ 2,
   có thể hoàn tác bằng cách nhân đôi lại rental_rate
   (giả sử chỉ giảm đúng 50% và chưa có thay đổi nào khác):
   -- LỆNH HOÀN TÁC:
   UPDATE sakila.film
   SET rental_rate = rental_rate * 2
   WHERE (rating = 'PG' OR rating = 'G')
   AND length > 100
   AND rental_rate < 2.99; 
   -- Lưu ý: rental_rate < 2.99 sau giảm → dùng điều kiện này để chọn đúng dòng.
   Lý do cần kế hoạch hoàn tác:
   - Đảm bảo an toàn dữ liệu trong các chiến dịch cập nhật hàng loạt.
   - Cho phép khôi phục nhanh chóng để giảm thiểu tác động kinh doanh.
   - Là yêu cầu bắt buộc trong quy trình quản trị dữ liệu chuyên nghiệp
     để đảm bảo tính chính xác và minh bạch.
3. ĐỀ XUẤT CẢI TIẾN QUY TRÌNH
   Để chiến dịch trong tương lai an toàn hơn:
   - Tạo thêm cột original_rental_rate để lưu trữ giá gốc:
       ALTER TABLE film ADD COLUMN original_rental_rate DECIMAL(4,2);
   - Trước khi UPDATE, sao chép giá gốc:
       UPDATE film SET original_rental_rate = rental_rate;
   - Kiểm thử bằng SELECT trước khi chạy UPDATE chính.
   - Yêu cầu phê duyệt từ bộ phận quản lý trước khi chạy lệnh UPDATE.
   - Sử dụng giao dịch (BEGIN; COMMIT; ROLLBACK;) nếu hệ thống hỗ trợ.
*/