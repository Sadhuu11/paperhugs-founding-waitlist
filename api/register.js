const { createClient } = require("@supabase/supabase-js");

module.exports = async function handler(req, res) {
  res.setHeader("Content-Type", "application/json");
  res.setHeader("Cache-Control", "no-store");
  if (req.method !== "POST") return res.status(405).json({ error: "Method not allowed." });

  const { name, email, country, consent } = req.body || {};
  if (!name || typeof name !== "string" || name.trim().length > 60 ||
      !email || typeof email !== "string" || email.length > 254 ||
      !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email) ||
      !country || typeof country !== "string" || country.trim().length === 0 || country.trim().length > 80 ||
      consent !== true) {
    return res.status(400).json({ error: "Please complete all fields and agree to the pilot contact notice." });
  }
  if (!process.env.SUPABASE_URL || !process.env.SUPABASE_SERVICE_ROLE_KEY) {
    return res.status(500).json({ error: "Waitlist is not configured yet. Please try again later." });
  }

  try {
    const supabase = createClient(process.env.SUPABASE_URL, process.env.SUPABASE_SERVICE_ROLE_KEY, {
      auth: { persistSession: false, autoRefreshToken: false }
    });
    const { data, error } = await supabase.rpc("register_paperhugs_waitlist", {
      p_name: name.trim(),
      p_email: email.trim().toLowerCase(),
      p_country: country.trim()
    });
    if (error) {
      if (error.message && error.message.toLowerCase().includes("duplicate")) {
        return res.status(409).json({ error: "This email is already on the waitlist." });
      }
      if (error.message && error.message.toLowerCase().includes("full")) {
        return res.status(409).json({ error: "The first 100 waitlist places have been filled." });
      }
      console.error("Waitlist registration error:", error.message);
      return res.status(500).json({ error: "We couldn't complete your registration. Please try again." });
    }
    return res.status(200).json({
      success: true,
      message: "You're on the StoryNest waitlist. Thank you for sharing a little space with us.",
      position: data && data.position ? data.position : null
    });
  } catch (err) {
    console.error("Waitlist error:", err);
    return res.status(500).json({ error: "Something went wrong. Please try again." });
  }
};