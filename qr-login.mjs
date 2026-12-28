import { renderSVG } from "uqr";

const QR_MODAL_ID = "topix-qr-login-modal";

function extractQrToken(raw) {
  if (typeof raw !== "string") return null;
  const trimmed = raw.trim();
  if (!trimmed) return null;
  try {
    const parsed = new URL(trimmed, window.location.origin);
    const param = parsed.searchParams.get("qr_login");
    if (param && param.trim()) return param.trim();
  } catch {
    // Fall through to raw token check.
  }
  if (/^[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+$/.test(trimmed)) {
    return trimmed;
  }
  return null;
}

async function exchangeQrToken(token) {
  const resp = await fetch("/api/auth/qr-exchange", {
    method: "POST",
    credentials: "same-origin",
    headers: { "content-type": "application/json" },
    body: JSON.stringify({ token }),
  });
  let data = null;
  try {
    data = await resp.json();
  } catch {
    // Non-JSON response.
  }
  if (!resp.ok) {
    const msg =
      (data && data.error && data.error.message) ||
      (data && data.message) ||
      `扫码登录失败 (${resp.status})`;
    throw new Error(msg);
  }
  return data;
}

function showTransientBanner(message, isError = true) {
  const banner = document.createElement("div");
  banner.textContent = message;
  Object.assign(banner.style, {
    position: "fixed",
    top: "16px",
    left: "50%",
    transform: "translateX(-50%)",
    zIndex: "9999",
    maxWidth: "min(92vw, 420px)",
    padding: "10px 16px",
    borderRadius: "12px",
    fontSize: "14px",
    fontWeight: "500",
    boxShadow: "0 8px 24px rgba(15, 34, 58, 0.16)",
    background: isError ? "#ffdad6" : "#dcf5e5",
    color: isError ? "#8c1d18" : "#1b6d3c",
    border: isError ? "1px solid rgba(198, 40, 40, 0.25)" : "1px solid rgba(27, 109, 60, 0.25)",
  });
  document.body.appendChild(banner);
  window.setTimeout(() => {
    banner.remove();
  }, 5000);
}

export async function consumeQrLoginFromUrl() {
  const url = new URL(window.location.href);
  const token = url.searchParams.get("qr_login");
  if (!token || !token.trim()) return false;

  url.searchParams.delete("qr_login");
  const cleanSearch = url.searchParams.toString();
  const cleanUrl = `${url.pathname}${cleanSearch ? `?${cleanSearch}` : ""}${url.hash}`;
  window.history.replaceState(null, "", cleanUrl);

  try {
    await exchangeQrToken(token.trim());
    return true;
  } catch (err) {
    const msg = err instanceof Error ? err.message : "二维码无效或已过期";
    showTransientBanner(`扫码登录失败：${msg}`, true);
    return false;
  }
}

function createModalShell(title, onCleanup) {
  const existing = document.getElementById(QR_MODAL_ID);
  if (existing) existing.remove();

  const overlay = document.createElement("div");
  overlay.id = QR_MODAL_ID;
  Object.assign(overlay.style, {
    position: "fixed",
    inset: "0",
    zIndex: "9990",
    background: "rgba(15, 29, 44, 0.56)",
    backdropFilter: "blur(6px)",
    WebkitBackdropFilter: "blur(6px)",
    display: "flex",
    alignItems: "center",
    justifyContent: "center",
    padding: "16px",
  });

  const card = document.createElement("div");
  Object.assign(card.style, {
    width: "min(92vw, 380px)",
    background: "#ffffff",
    color: "#15222f",
    borderRadius: "20px",
    padding: "20px",
    boxShadow: "0 16px 40px rgba(15, 34, 58, 0.22)",
    display: "flex",
    flexDirection: "column",
    gap: "14px",
  });

  const header = document.createElement("div");
  Object.assign(header.style, {
    display: "flex",
    alignItems: "center",
    justifyContent: "space-between",
    gap: "12px",
  });

  const heading = document.createElement("div");
  heading.textContent = title;
  Object.assign(heading.style, {
    fontSize: "17px",
    fontWeight: "600",
  });

  const closeBtn = document.createElement("button");
  closeBtn.type = "button";
  closeBtn.textContent = "关闭";
  Object.assign(closeBtn.style, {
    border: "1px solid rgba(24, 52, 82, 0.16)",
    background: "#f3f7fb",
    color: "#15222f",
    borderRadius: "999px",
    padding: "6px 14px",
    fontSize: "13px",
    cursor: "pointer",
  });

  const body = document.createElement("div");
  Object.assign(body.style, {
    display: "flex",
    flexDirection: "column",
    alignItems: "center",
    gap: "12px",
    textAlign: "center",
  });

  let closed = false;
  const close = () => {
    if (closed) return;
    closed = true;
    window.removeEventListener("keydown", onKeyDown);
    if (onCleanup) onCleanup();
    overlay.remove();
  };

  const onKeyDown = (ev) => {
    if (ev.key === "Escape") close();
  };

  closeBtn.addEventListener("click", close);
  overlay.addEventListener("click", (ev) => {
    if (ev.target === overlay) close();
  });
  window.addEventListener("keydown", onKeyDown);

  header.appendChild(heading);
  header.appendChild(closeBtn);
  card.appendChild(header);
  card.appendChild(body);
  overlay.appendChild(card);
  document.body.appendChild(overlay);

  return { body, close, isClosed: () => closed };
}

function showQrLoginModal() {
  let countdownTimer = null;
  const stopTimer = () => {
    if (countdownTimer !== null) {
      window.clearInterval(countdownTimer);
      countdownTimer = null;
    }
  };

  const { body, isClosed } = createModalShell("手机扫码登录", stopTimer);

  const qrBox = document.createElement("div");
  Object.assign(qrBox.style, {
    width: "240px",
    height: "240px",
    borderRadius: "16px",
    border: "1px solid rgba(24, 52, 82, 0.12)",
    background: "#ffffff",
    display: "flex",
    alignItems: "center",
    justifyContent: "center",
    overflow: "hidden",
    padding: "10px",
  });

  const statusText = document.createElement("div");
  Object.assign(statusText.style, {
    fontSize: "13px",
    color: "#4f6478",
  });

  const hintText = document.createElement("div");
  hintText.textContent = "使用手机系统相机，或在手机浏览器登录页点击「扫码登录」扫描此二维码";
  Object.assign(hintText.style, {
    fontSize: "12px",
    color: "#4f6478",
    lineHeight: "1.5",
  });

  const refreshBtn = document.createElement("button");
  refreshBtn.type = "button";
  refreshBtn.textContent = "刷新二维码";
  Object.assign(refreshBtn.style, {
    border: "none",
    background: "#1f74cc",
    color: "#ffffff",
    borderRadius: "999px",
    padding: "8px 18px",
    fontSize: "14px",
    fontWeight: "500",
    cursor: "pointer",
  });

  body.appendChild(qrBox);
  body.appendChild(statusText);
  body.appendChild(refreshBtn);
  body.appendChild(hintText);

  const loadQr = async () => {
    stopTimer();
    refreshBtn.disabled = true;
    statusText.style.color = "#4f6478";
    statusText.textContent = "正在生成登录二维码...";
    qrBox.innerHTML = "";

    try {
      const resp = await fetch("/api/auth/qr-token", {
        method: "POST",
        credentials: "same-origin",
        headers: { "content-type": "application/json" },
      });
      let data = null;
      try {
        data = await resp.json();
      } catch {
        // Ignore parse error.
      }
      if (isClosed()) return;
      if (!resp.ok || !data || !data.token) {
        const msg =
          (data && data.error && data.error.message) ||
          (data && data.message) ||
          `获取二维码失败 (${resp.status})`;
        throw new Error(msg);
      }

      const qrUrl = `${window.location.origin}/?qr_login=${encodeURIComponent(data.token)}`;
      const svg = renderSVG(qrUrl, {
        ecc: "M",
        border: 2,
        pixelSize: 8,
        whiteColor: "#ffffff",
        blackColor: "#15222f",
      });
      qrBox.innerHTML = svg;
      const svgEl = qrBox.querySelector("svg");
      if (svgEl) {
        svgEl.style.width = "100%";
        svgEl.style.height = "100%";
        svgEl.style.display = "block";
      }

      let remaining = Number(data.expires_in_sec ?? data.expires_in ?? data.expires_in_seconds) || 120;
      const renderCountdown = () => {
        if (remaining <= 0) {
          stopTimer();
          statusText.style.color = "#8a5300";
          statusText.textContent = "二维码已过期，请点击下方按钮刷新";
          qrBox.style.opacity = "0.35";
        } else {
          statusText.style.color = "#4f6478";
          statusText.textContent = `有效期剩余 ${remaining} 秒`;
          qrBox.style.opacity = "1";
        }
      };
      renderCountdown();
      countdownTimer = window.setInterval(() => {
        remaining -= 1;
        renderCountdown();
      }, 1000);
    } catch (err) {
      if (isClosed()) return;
      statusText.style.color = "#c62828";
      statusText.textContent = err instanceof Error ? err.message : "生成二维码失败";
    } finally {
      refreshBtn.disabled = false;
    }
  };

  refreshBtn.addEventListener("click", () => {
    void loadQr();
  });
  void loadQr();
}

async function isNativeQrDetectorAvailable() {
  if (typeof window.BarcodeDetector !== "function") return false;
  if (typeof window.BarcodeDetector.getSupportedFormats === "function") {
    try {
      const formats = await window.BarcodeDetector.getSupportedFormats();
      return Array.isArray(formats) && formats.includes("qr_code");
    } catch {
      return false;
    }
  }
  return true;
}

function scanQrLoginModal() {
  let mediaStream = null;
  let rafId = null;
  let exchanging = false;

  const stopCamera = () => {
    if (rafId !== null) {
      window.cancelAnimationFrame(rafId);
      rafId = null;
    }
    if (mediaStream) {
      for (const track of mediaStream.getTracks()) {
        track.stop();
      }
      mediaStream = null;
    }
  };

  const { body, close, isClosed } = createModalShell("扫码登录", stopCamera);

  const statusText = document.createElement("div");
  statusText.textContent = "正在启动相机...";
  Object.assign(statusText.style, {
    fontSize: "13px",
    color: "#4f6478",
    lineHeight: "1.6",
  });
  body.appendChild(statusText);

  const showFallback = (reason) => {
    stopCamera();
    body.innerHTML = "";
    const msg = document.createElement("div");
    msg.textContent = reason;
    Object.assign(msg.style, {
      fontSize: "14px",
      color: "#15222f",
      lineHeight: "1.65",
      padding: "10px 4px",
    });
    const tip = document.createElement("div");
    tip.textContent = "提示：使用手机系统相机直接扫描电脑端「手机扫码登录」二维码并打开链接，即可自动完成登录。";
    Object.assign(tip.style, {
      fontSize: "13px",
      color: "#4f6478",
      background: "#eaf2f9",
      borderRadius: "12px",
      padding: "12px",
      lineHeight: "1.6",
    });
    body.appendChild(msg);
    body.appendChild(tip);
  };

  const startScanner = async () => {
    const supported = await isNativeQrDetectorAvailable();
    if (isClosed()) return;
    if (!supported || !navigator.mediaDevices || typeof navigator.mediaDevices.getUserMedia !== "function") {
      showFallback("当前浏览器不支持网页内原生扫码（BarcodeDetector）。");
      return;
    }

    try {
      mediaStream = await navigator.mediaDevices.getUserMedia({
        video: { facingMode: { ideal: "environment" } },
        audio: false,
      });
    } catch (err) {
      if (isClosed()) return;
      const reason =
        err instanceof Error && err.name === "NotAllowedError"
          ? "未获得相机权限，无法在网页内扫码。"
          : "无法打开后置摄像头。";
      showFallback(reason);
      return;
    }

    if (isClosed()) {
      stopCamera();
      return;
    }

    const videoWrap = document.createElement("div");
    Object.assign(videoWrap.style, {
      position: "relative",
      width: "100%",
      aspectRatio: "1 / 1",
      maxHeight: "300px",
      borderRadius: "16px",
      overflow: "hidden",
      background: "#0f1d2c",
    });

    const video = document.createElement("video");
    video.autoplay = true;
    video.playsInline = true;
    video.muted = true;
    video.srcObject = mediaStream;
    Object.assign(video.style, {
      width: "100%",
      height: "100%",
      objectFit: "cover",
      display: "block",
    });

    const frame = document.createElement("div");
    Object.assign(frame.style, {
      position: "absolute",
      inset: "18%",
      border: "2px solid rgba(255, 255, 255, 0.85)",
      borderRadius: "14px",
      boxShadow: "0 0 0 9999px rgba(15, 29, 44, 0.28)",
      pointerEvents: "none",
    });

    videoWrap.appendChild(video);
    videoWrap.appendChild(frame);
    body.insertBefore(videoWrap, statusText);
    statusText.textContent = "请将电脑端显示的登录二维码对准取景框";

    try {
      await video.play();
    } catch {
      // Some browsers resolve autoplay implicitly.
    }

    const detector = new window.BarcodeDetector({ formats: ["qr_code"] });
    let lastDetectTs = 0;

    const tick = async (ts) => {
      if (isClosed() || exchanging) return;
      if (ts - lastDetectTs >= 150 && video.readyState >= 2) {
        lastDetectTs = ts;
        try {
          const codes = await detector.detect(video);
          for (const code of codes) {
            const token = extractQrToken(code && code.rawValue);
            if (token) {
              exchanging = true;
              stopCamera();
              statusText.style.color = "#1f74cc";
              statusText.textContent = "已识别二维码，正在验证登录...";
              try {
                await exchangeQrToken(token);
                if (isClosed()) return;
                close();
                window.location.reload();
              } catch (err) {
                if (isClosed()) return;
                exchanging = false;
                statusText.style.color = "#c62828";
                statusText.textContent = err instanceof Error ? err.message : "二维码无效或已过期";
              }
              return;
            }
          }
        } catch {
          // Ignore single-frame detection errors.
        }
      }
      rafId = window.requestAnimationFrame((nextTs) => {
        void tick(nextTs);
      });
    };

    rafId = window.requestAnimationFrame((nextTs) => {
      void tick(nextTs);
    });
  };

  void startScanner();
}

export function installQrLoginHelpers() {
  window.__topixShowQrLogin = showQrLoginModal;
  window.__topixScanQrLogin = scanQrLoginModal;
}
