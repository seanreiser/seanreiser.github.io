/* site.js — interactive behavior for seanreiser.com.
   Mobile menu, long-post Continue reading accordion, and Copy link.
   No framework; plain JavaScript.
*/
(function () {
  "use strict";

  /* Mobile slide-out menu */

  var menuButton = document.getElementById("menu-toggle");
  var mobilePanel = document.getElementById("mobile-panel");
  var mobileBackdrop = document.getElementById("mobile-backdrop");
  var closeButton = document.getElementById("mobile-close");

  function openMenu() {
    if (!mobilePanel || !menuButton) return;
    mobilePanel.hidden = false;
    mobileBackdrop.hidden = false;
    menuButton.setAttribute("aria-expanded", "true");
    if (closeButton) closeButton.focus();
  }

  function closeMenu() {
    if (!mobilePanel || !menuButton) return;
    mobilePanel.hidden = true;
    mobileBackdrop.hidden = true;
    menuButton.setAttribute("aria-expanded", "false");
    menuButton.focus();
  }

  if (menuButton && mobilePanel) {
    menuButton.addEventListener("click", function () {
      if (mobilePanel.hidden) {
        openMenu();
      } else {
        closeMenu();
      }
    });
  }

  if (closeButton) {
    closeButton.addEventListener("click", closeMenu);
  }

  if (mobileBackdrop) {
    mobileBackdrop.addEventListener("click", closeMenu);
  }

  document.addEventListener("keydown", function (event) {
    if (event.key === "Escape" && mobilePanel && !mobilePanel.hidden) {
      closeMenu();
    }
  });

  if (mobilePanel) {
    mobilePanel.addEventListener("click", function (event) {
      if (event.target.closest("a")) {
        closeMenu();
      }
    });
  }

  /* Long-post Continue reading accordion */

  var toggles = document.querySelectorAll(".btn-continue[data-toggle-target]");
  toggles.forEach(function (toggle) {
    toggle.addEventListener("click", function () {
      var target = document.getElementById(toggle.getAttribute("data-toggle-target"));
      if (!target) return;
      var expanded = toggle.getAttribute("aria-expanded") === "true";
      toggle.setAttribute("aria-expanded", String(!expanded));
      target.hidden = expanded;
      var label = toggle.querySelector(".btn-continue-label");
      if (label) {
        label.textContent = expanded ? "Continue reading" : "Show less";
      }
    });
  });

  /* Copy link */

  var liveRegion = document.getElementById("copy-live-region");

  function announce(message) {
    if (!liveRegion) return;
    liveRegion.textContent = "";
    window.setTimeout(function () {
      liveRegion.textContent = message;
    }, 50);
  }

  function copyText(text, done) {
    if (navigator.clipboard && navigator.clipboard.writeText) {
      navigator.clipboard.writeText(text).then(function () {
        done(true);
      }, function () {
        copyTextFallback(text, done);
      });
    } else {
      copyTextFallback(text, done);
    }
  }

  function copyTextFallback(text, done) {
    var area = document.createElement("textarea");
    area.value = text;
    area.setAttribute("readonly", "");
    area.style.position = "absolute";
    area.style.left = "-9999px";
    document.body.appendChild(area);
    area.select();
    var ok = false;
    try {
      ok = document.execCommand("copy");
    } catch (err) {
      ok = false;
    }
    document.body.removeChild(area);
    done(ok);
  }

  var copyButtons = document.querySelectorAll("[data-copy-link]");
  copyButtons.forEach(function (button) {
    button.addEventListener("click", function () {
      var url = button.getAttribute("data-copy-link");
      if (!url) return;
      copyText(url, function (ok) {
        announce(ok ? "Link copied" : "Copy failed. The link is " + url);
      });
    });
  });
})();
