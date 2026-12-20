// The one paid image call. OpenAI's GPT Image 2.6 by default; Google's Gemini image models
// as the other choice. Both are asked for the smallest useful size (1024 x 1024 JPEG).
//
// IMAGE_PROVIDER = "openai" (default) or "gemini"
// OPENAI_IMAGE_MODEL  default gpt-image-2.6-sunburst (OpenAI's editing model, same price as flare)
// OPENAI_IMAGE_QUALITY default low (cheapest); medium or high cost more and look sharper
// GEMINI_IMAGE_MODEL  default gemini-3.1-flash-image
// GEMINI_IMAGE_SIZE   default 1K

export class ImageError extends Error {
  constructor(message, status, code) {
    super(message);
    this.status = status;
    this.code = code;
  }
}

async function openaiEdit(env, { photoB64, prompt, safetyId }) {
  const res = await fetch("https://api.openai.com/v1/images/edits", {
    method: "POST",
    headers: { Authorization: `Bearer ${env.OPENAI_API_KEY}`, "Content-Type": "application/json" },
    body: JSON.stringify({
      model: env.OPENAI_IMAGE_MODEL || "gpt-image-2.6-sunburst",
      prompt,
      images: [{ image_url: `data:image/jpeg;base64,${photoB64}` }],
      size: "1024x1024",
      quality: env.OPENAI_IMAGE_QUALITY || "low",
      output_format: "jpeg",
      output_compression: 82,
      n: 1,
      store: false,
      safety_identifier: safetyId,
    }),
  });
  const body = await res.json().catch(() => ({}));
  if (!res.ok) {
    const code = body?.error?.code || body?.error?.type || "image_failed";
    throw new ImageError(body?.error?.message || `Image model returned ${res.status}`, res.status, code);
  }
  const b64 = body?.data?.[0]?.b64_json;
  if (!b64) throw new ImageError("Image model returned no image", 502, "no_image");
  return { b64, mime: "image/jpeg", model: body.model || env.OPENAI_IMAGE_MODEL || "gpt-image-2.6-sunburst", usage: body.usage || null };
}

async function geminiEdit(env, { photoB64, prompt }) {
  const model = env.GEMINI_IMAGE_MODEL || "gemini-3.1-flash-image";
  const res = await fetch(`https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent`, {
    method: "POST",
    headers: { "x-goog-api-key": env.GEMINI_API_KEY, "Content-Type": "application/json" },
    body: JSON.stringify({
      contents: [{ role: "user", parts: [{ text: prompt }, { inline_data: { mime_type: "image/jpeg", data: photoB64 } }] }],
      generationConfig: {
        responseModalities: ["IMAGE"],
        imageConfig: { aspectRatio: "1:1", imageSize: env.GEMINI_IMAGE_SIZE || "1K" },
      },
    }),
  });
  const body = await res.json().catch(() => ({}));
  if (!res.ok) throw new ImageError(body?.error?.message || `Image model returned ${res.status}`, res.status, body?.error?.status || "image_failed");
  const parts = body?.candidates?.[0]?.content?.parts || [];
  const img = parts.find((p) => p.inlineData?.data || p.inline_data?.data);
  const b64 = img?.inlineData?.data || img?.inline_data?.data;
  const mime = img?.inlineData?.mimeType || img?.inline_data?.mime_type || "image/png";
  if (!b64) {
    const reason = body?.candidates?.[0]?.finishReason || body?.promptFeedback?.blockReason || "no_image";
    throw new ImageError(`Image model returned no image (${reason})`, 502, String(reason).toLowerCase());
  }
  return { b64, mime, model, usage: body.usageMetadata || null };
}

export async function editImage(env, args) {
  const provider = (env.IMAGE_PROVIDER || "openai").toLowerCase();
  if (provider === "gemini") return geminiEdit(env, args);
  return openaiEdit(env, args);
}
