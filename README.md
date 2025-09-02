# TxM-CayXang
TxM-CayXang
Đứng gần trụ xăng → ox_target hiển thị 2 option:
:oil: Đổ xăng (fuel nozzle flow).
:fuelpump: Mua can xăng (jerrycan).
Khi chọn Đổ xăng →Người chơi cầm vòi xăng trên tay.
Bật UI của bạn (SendNUIMessage({action='onPanel', fuel=...})) để nhập số lượng muốn mua + thanh toán.
Sau khi thanh toán thành công →Người chơi vẫn cầm vòi.
Đi lại gần xe → ở vị trí hông xe hiển thị 3D Text nhỏ: [E] Bơm xăng.
Nhấn E tại xe →Vòi xăng gắn tạm lên xe.
Bắt đầu đổ xăng (fuel tăng dần, trừ tiền).
Trên xe hiển thị 3D Text: [E] Gỡ vòi bơm + số lít đang chạy.
Người chơi có thể di chuyển thoải mái trong khi xăng vẫn đổ.
Người chơi có thể:
Đợi đầy → tự động dừng.
Hoặc E để gỡ vòi sớm hơn → ngừng đổ.
Khi gỡ vòi xong → quay lại trụ xăng sẽ hiện 3D Text: [E] Trả vòi bơm.
Nhấn E tại trụ → vòi biến mất, tắt UI, reset trạng thái.
