import { main$bang, reload$bang } from "./js-out/app.wasi.web.mjs";
import { consumeQrLoginFromUrl, installQrLoginHelpers } from "./qr-login.mjs";

async function boot() {
  await consumeQrLoginFromUrl();
  installQrLoginHelpers();
  main$bang();
}

void boot();

if (import.meta.hot) {
  import.meta.hot.accept("./js-out/app.wasi.web.mjs", (main) => {
    main.reload$bang();
  });
}
