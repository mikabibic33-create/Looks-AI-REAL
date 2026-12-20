// Cloudflare Workers entry. Deploy with `npm run deploy` (see README).
import { handle } from "./http.js";

export default {
  fetch(request, env) {
    return handle(request, env);
  },
};
