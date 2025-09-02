// ui/app.js
const MAX = 100;
let maxFuel = 100;

const RES = (typeof GetParentResourceName === "function")
  ? GetParentResourceName()
  : "origen_fuel";

function nuiPost(endpoint, payload, cb) {
  $.post(`https://${RES}/${endpoint}`, JSON.stringify(payload || {}), cb);
}

function closePanel() {
  $("body").fadeOut();
  $(".fuelManage").fadeOut(100, () => {
    $(".depotProgbar, .newProgbar").css("height", "0%");
    $("#name").val(0);
    $("#toPay").text("0$");
  });
}

window.addEventListener("message", (event) => {
  const data = event.data || {};
  switch (data.action) {
    case "onPanel":
      $("body").fadeIn();
      $(".fuelManage").fadeIn(100);
      $("#name").val(0);
      $("#toPay").text("0$");
      break;

    case "offPanel":
    case "fuelCompleted":
      closePanel();
      break;
  }

  // fuel hiện tại của xe (0..100)
  if (typeof data.fuel === "number") {
    const fuel = Math.max(0, Math.min(MAX, Math.round(data.fuel)));
    maxFuel = MAX - fuel; // phần còn trống
    $(".depotProgbar").css("height", fuel + "%");
    $(".newProgbar").css("height", "0%");
  }
});

// ====== DOM READY ======
$(function () {
  $(document).on("keydown", function (e) {
    const k = e.which || e.keyCode;
    if (k === 27 || k === 118) {
      nuiPost("close");
      closePanel();
    }
  });
  $(".buyButton").on("click", function () {
    const amount = parseInt($("#name").val(), 10) || 0;
    if (amount <= 0) return;

    nuiPost("acceptBuy", {}, function (cb) {
      if (cb === "ok") {
        // hoạt ảnh thanh lên (chỉ mang tính thị giác)
        $(".depotProgbar").animate(
          { height: `+=${amount}%` },
          amount * 1500,            // đồng bộ với client TICK_FLOW_MS
          "linear"
        );
      }
    });
  });
  $("#name").on("input", function () {
    let val = parseInt($(this).val(), 10);
    if (isNaN(val)) val = 0;
    if (val > maxFuel) val = maxFuel;
    if (val > MAX) val = MAX;
    if (val < 0) val = 0;

    $(this).val(val);

    if (val === 0) {
      $("#toPay").text("0$");
      $(".newProgbar").css("height", "0%");
      return;
    }

    $(".newProgbar").css("height", `${val}%`);
    nuiPost("getPrice", { amount: val }, function (price) {
      $("#toPay").text(`${price}$`);
    });
  });
});
