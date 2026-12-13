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
      if (!expanded) {
        /* Expanding only: move focus to the first (second overall)
           paragraph, so VoiceOver reads from there. Collapsing leaves
           focus on the button, as before. Guarded: nothing breaks if
           the paragraph is missing. */
        var firstParagraph = target.querySelector("p");
        if (firstParagraph) {
          firstParagraph.focus();
        }
      }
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

  /* Share dialog (Bootstrap modal, one shared dialog for all listing entries) */

  var shareModal = document.getElementById("share-modal");
  var shareModalTitle = document.getElementById("share-modal-title");
  var shareModalFacebook = document.getElementById("share-modal-facebook");
  var shareModalX = document.getElementById("share-modal-x");
  var shareModalBluesky = document.getElementById("share-modal-bluesky");
  var shareModalThreads = document.getElementById("share-modal-threads");
  var shareModalEmail = document.getElementById("share-modal-email");
  var shareModalCopy = document.getElementById("share-modal-copy");
  var shareModalPermalink = document.getElementById("share-modal-permalink");
  var shareModalMarkdown = document.getElementById("share-modal-markdown");
  var shareModalMarkdownFile = document.getElementById("share-modal-markdown-file");

  /* Short-post titles start with their date ("December 10, 2026: ...");
     long-post titles do not. Used only for the modal Copy link label. */
  function isShortPostTitle(title) {
    return /^(January|February|March|April|May|June|July|August|September|October|November|December) \d{1,2}, \d{4}: /.test(title);
  }

  var shareButtons = document.querySelectorAll(".btn-share");
  shareButtons.forEach(function (button) {
    button.addEventListener("click", function () {
      var data = button.dataset;
      var title = data.shareTitle || "";
      if (shareModalTitle) {
        shareModalTitle.textContent = "Share " + title;
      }
      if (shareModalFacebook) shareModalFacebook.setAttribute("href", data.shareFacebook || "");
      if (shareModalX) shareModalX.setAttribute("href", data.shareX || "");
      if (shareModalBluesky) shareModalBluesky.setAttribute("href", data.shareBluesky || "");
      if (shareModalThreads) shareModalThreads.setAttribute("href", data.shareThreads || "");
      if (shareModalEmail) shareModalEmail.setAttribute("href", data.shareEmail || "");
      if (shareModalCopy) {
        /* The Copy link listener bound at load reads this attribute at click
           time, so updating it here is all the modal needs. */
        shareModalCopy.setAttribute("data-copy-link", data.canonical || "");
        shareModalCopy.setAttribute("aria-label", isShortPostTitle(title) ? "Copy link to this short post" : "Copy link to this article");
      }
      if (shareModalPermalink) {
        shareModalPermalink.setAttribute("href", data.permalink || "");
      }
      if (shareModalMarkdown) {
        shareModalMarkdown.setAttribute("href", data.markdown || "");
      }
      if (shareModalMarkdownFile) {
        shareModalMarkdownFile.setAttribute("href", data.markdownFile || "");
      }
      /* Escape, backdrop click, focus trap and focus return are Bootstrap's
         job. Guarded so a missing Bootstrap bundle breaks nothing. */
      if (shareModal && window.bootstrap && window.bootstrap.Modal) {
        window.bootstrap.Modal.getOrCreateInstance(shareModal).show();
      }
    });
  });
})();
