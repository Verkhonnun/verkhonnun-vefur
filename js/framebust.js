/* Vörn gegn clickjacking: meta-CSP getur ekki sett frame-ancestors, svo stjórnborðið
   er falið (html { display:none } í admin.html) nema það sé efsti gluggi. */
(function () {
  if (window.top === window.self) {
    var s = document.getElementById("vh-antiframe");
    if (s) s.remove();
  } else {
    try { window.top.location = window.self.location; } catch (e) {}
  }
})();
