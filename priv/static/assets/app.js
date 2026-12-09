let csrfToken = document.querySelector("meta[name='csrf-token']").getAttribute("content");
const Hooks = {
  ImageFocus: {
    mounted() {
      this.previousOverflow = document.body.style.overflow;
      this.opener = document.getElementById("open-image-focus");
      this.closing = false;
      this.closeFocus = () => {
        if (this.closing) return;
        this.closing = true;
        this.releaseModal();
        this.pushEvent("close_image_focus", {});
      };
      this.releaseModal = () => {
        // close() releases the browser's native modal interaction lock.
        if (this.el.open) this.el.close();
        document.body.style.overflow = this.previousOverflow;
        if (this.opener?.isConnected) this.opener.focus({preventScroll: true});
      };
      this.el.addEventListener("cancel", e => { e.preventDefault(); this.closeFocus(); });
      this.el.addEventListener("click", e => {
        if (e.target === this.el || e.target.closest("#focus-close")) {
          e.preventDefault(); e.stopPropagation(); this.closeFocus();
        }
      });
      this.el.addEventListener("keydown", e => {
        if (e.key === "ArrowLeft" || e.key === "ArrowRight") {
          e.preventDefault(); this.pushEvent("image_step", {direction: e.key === "ArrowLeft" ? "prev" : "next"});
        }
      });
      this.el.showModal();
      document.body.style.overflow = "hidden";
    },
    destroyed() { this.releaseModal(); }
  },
  PageEntry: {
    mounted() { window.scrollTo({top: 0, behavior: "instant"}); }
  }
};
let liveSocket = new LiveView.LiveSocket("/live", Phoenix.Socket, {hooks: Hooks, dom: {
  onBeforeElUpdated(from, to) {
    if (from.id === "image-focus" && from.open) to.setAttribute("open", "");
    // Native disclosure state belongs to the browser, not the LiveView render.
    if (from.tagName === "DETAILS" && to.tagName === "DETAILS" && from.closest(".detail")) {
      to.toggleAttribute("open", from.open);
    }
  }
}, params: {_csrf_token: csrfToken}});
liveSocket.connect();
