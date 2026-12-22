import { cancel, next } from "@ember/runloop";
import { apiInitializer } from "discourse/lib/api";
import Composer from "discourse/models/composer";

const EDITOR_READY_SELECTOR = "textarea.d-editor-input, .ProseMirror";

export default apiInitializer((api) => {
  const composer = api.container.lookup("service:composer");
  const site = api.container.lookup("service:site");
  let editorObserver;
  let fullscreenTimer;

  const cleanup = () => {
    editorObserver?.disconnect();
    editorObserver = null;
    if (fullscreenTimer) {
      cancel(fullscreenTimer);
      fullscreenTimer = null;
    }
  };

  api.onAppEvent("composer:will-close", cleanup);

  api.onAppEvent("composer:will-open", () => {
    cleanup();

    if (!site.desktopView || !composer.model) {
      return;
    }

    if (settings.full_height_not_fullscreen) {
      return document.documentElement.style.setProperty(
        "--composer-height",
        "100vh"
      );
    }

    if (
      !settings.fullscreen_for_new_topics &&
      composer.model.draftKey === Composer.NEW_TOPIC_KEY
    ) {
      return;
    }

    const enterFullscreen = () => {
      fullscreenTimer = next(() => {
        fullscreenTimer = null;
        if (composer.model?.viewOpen) {
          composer.model.set("composeState", Composer.FULLSCREEN);
        }
      });
    };

    const replyControl = document.querySelector("#reply-control");
    if (!replyControl || replyControl.querySelector(EDITOR_READY_SELECTOR)) {
      enterFullscreen();
      return;
    }

    editorObserver = new MutationObserver(() => {
      if (replyControl.querySelector(EDITOR_READY_SELECTOR)) {
        cleanup();
        enterFullscreen();
      }
    });

    editorObserver.observe(replyControl, {
      childList: true,
      subtree: true,
      attributes: true,
      attributeFilter: ["class"],
    });
  });
});
