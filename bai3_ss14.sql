create database ss14_b3;
use ss14_b3;

-- phần 1: xác định input và output
-- input
-- p_patient_id     : mã bệnh nhân
-- p_medicine_id    : mã thuốc
-- p_quantity       : số lượng cấp phát

-- output
-- p_message        : thông báo trạng thái trả về cho người dùng

-- loại tham số đề xuất
-- in  : dùng để nhận dữ liệu đầu vào
-- out : dùng để trả về thông báo trạng thái


-- phần 2: giải pháp xử lý

-- bước 1
-- bắt đầu transaction

-- bước 2
-- kiểm tra số lượng tồn kho thuốc

-- bước 3
-- nếu tồn kho không đủ
-- rollback toàn bộ transaction
-- trả về thông báo lỗi

-- bước 4
-- nếu tồn kho hợp lệ
-- trừ số lượng thuốc trong kho

-- bước 5
-- tính tiền thuốc và cộng vào công nợ bệnh nhân

-- bước 6
-- commit transaction

-- bước 7
-- trả về thông báo thành công


-- phần 3: triển khai procedure

drop procedure if exists dispensemedicine;

delimiter //

create procedure dispensemedicine(
    in p_patient_id int,
    in p_medicine_id int,
    in p_quantity int,
    out p_message varchar(255)
)
begin

    declare v_stock int;
    declare v_price decimal(18,2);
    declare v_total decimal(18,2);

    -- bắt lỗi sql
    declare exit handler for sqlexception
    begin
        rollback;

        set p_message = 'loi he thong - giao dich da rollback';
    end;

    -- bắt đầu transaction
    start transaction;

    -- lấy tồn kho và giá thuốc
    select stock, price
    into v_stock, v_price
    from medicines
    where medicine_id = p_medicine_id;

    -- kiểm tra tồn kho
    if v_stock < p_quantity then

        rollback;

        set p_message = 'loi: so luong ton kho khong du';

    else

        -- trừ thuốc trong kho
        update medicines
        set stock = stock - p_quantity
        where medicine_id = p_medicine_id;

        -- tính tổng tiền
        set v_total = v_price * p_quantity;

        -- cộng vào công nợ bệnh nhân
        update patient_invoices
        set total_due = total_due + v_total
        where patient_id = p_patient_id;

        -- xác nhận transaction
        commit;

        set p_message = 'da cap phat thanh cong';

    end if;

end //

delimiter ;


-- phần 4: kiểm thử trường hợp hợp lệ

call dispensemedicine(
    1,
    1,
    2,
    @message
);

select @message;

select *
from medicines
where medicine_id = 1;

select *
from patient_invoices
where patient_id = 1;


-- phần 5: kiểm thử trường hợp vượt tồn kho

call dispensemedicine(
    1,
    2,
    10,
    @message
);

select @message;

select *
from medicines
where medicine_id = 2;

select *
from patient_invoices
where patient_id = 1;