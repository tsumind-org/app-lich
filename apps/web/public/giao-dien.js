// Đặt giao diện theo hệ thống trước khi trang được vẽ, và đổi theo khi người
// dùng đổi giao diện của máy. Sản phẩm TsuMIND không có nút đổi giao diện
// riêng: nó đi theo hệ điều hành (PRODUCT_POLICY.md).
(function () {
  var truyVan = window.matchMedia('(prefers-color-scheme: dark)');

  function apDung() {
    document.documentElement.dataset.theme = truyVan.matches ? 'dark' : 'light';
  }

  apDung();
  truyVan.addEventListener('change', apDung);
})();
