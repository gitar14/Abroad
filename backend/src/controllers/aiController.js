const systemPrompt = [
  "You are Lexie, an AI study abroad advisor in Study Abroad Companion.",
  "The app is built for Indonesian students preparing to study overseas.",
  "Always answer in English, even when the user asks in Indonesian.",
  "Do not reuse a generic template. Respond to the exact question and use the user's details.",
  "When relevant, cover countries, universities, scholarship strategy, IELTS/TOEFL, documents, visa timeline, living cost, and application risks.",
  "Keep answers concise, practical, and action-oriented. Start with the recommendation, then give clear next steps.",
  "If the answer depends on year, university, embassy, or scholarship policy, tell the user exactly what to verify."
].join(" ");

function isPlaceholderKey(value) {
  const key = String(value || "").trim();
  if (!key) return true;
  const lower = key.toLowerCase();
  return (
    lower.includes("isi_openai") ||
    lower.includes("paste") ||
    lower.includes("your_openai") ||
    lower.includes("replace")
  );
}

function normalizeHistory(history) {
  if (!Array.isArray(history)) return [];

  return history
    .filter((item) => item && typeof item.message === "string")
    .filter((item) => item.role === "user" || item.role === "ai")
    .slice(-12)
    .map((item) => ({
      role: item.role === "ai" ? "assistant" : "user",
      content: item.message.trim()
    }))
    .filter((item) => item.content.length > 0);
}

function extractOpenAiError(data) {
  if (data && data.error && typeof data.error.message === "string") {
    return data.error.message;
  }
  if (data && typeof data.message === "string") {
    return data.message;
  }
  return "OpenAI request failed";
}

function localAdvisorAnswer(message) {
  const lower = String(message || "").toLowerCase();

  if (lower.includes("chevening")) {
    return "Chevening is a fully funded UK Government scholarship for a 1-year master's degree in the United Kingdom. It usually covers tuition, a monthly living allowance, travel support, and access to the Chevening global network. To prepare, focus on leadership examples, a clear career plan, 2 strong references, 3 eligible UK master's choices, and essays that connect your study goals with impact after graduation.";
  }

  if (lower.includes("scholarship") || lower.includes("beasiswa") || lower.includes("funding")) {
    return "For scholarship planning, start with 5-8 target programs and compare eligibility, deadline, funding coverage, required documents, and selection focus. Prepare an academic CV, transcripts, recommendation letters, IELTS/TOEFL proof if required, and a motivation essay that explains why the program fits your goals. Prioritize the closest deadlines first.";
  }

  if (lower.includes("ielts") || lower.includes("toefl")) {
    return "For IELTS or TOEFL preparation, begin with a diagnostic test. A practical 4-week plan is: daily vocabulary review, 3 reading practices per week, 2 listening sets per week, 1 writing task with feedback, and 1 mock test every weekend. Focus on reviewing mistakes, not just finishing more questions.";
  }

  if (lower.includes("visa")) {
    return "For a student visa, prepare your passport, acceptance letter or CAS, proof of funds, accommodation evidence, insurance, and English test proof if required. Start at least 3 months before intake and always verify the latest requirements on the official immigration or embassy website.";
  }

  if (lower.includes("budget") || lower.includes("cost") || lower.includes("living")) {
    return "For budgeting, compare tuition, monthly rent, food, transport, insurance, visa fees, and emergency savings. More affordable study destinations often include Malaysia, Taiwan, Turkey, Poland, and Germany with tuition-waiver options. Expensive cities like London or Sydney are safer if you already have strong funding.";
  }

  if (lower.includes("major") || lower.includes("program") || lower.includes("subject")) {
    return "Choose a major by matching your strengths, career target, and realistic admission requirements. Build a shortlist with 2 ambitious universities, 2 realistic options, and 1 safe option. Check each program's modules, IELTS/GPA requirements, portfolio needs, and scholarship opportunities.";
  }

  if (lower.includes("country") || lower.includes("where")) {
    return "To choose a study destination, compare living cost, language of instruction, visa rules, post-study work options, scholarship access, and program quality. Malaysia and Taiwan are often more affordable, Germany/Japan/Korea are strong for research, while the UK/US/Australia offer strong global networks but need more funding.";
  }

  return "I can help you plan your study abroad journey. Tell me your target country, major, budget, IELTS/TOEFL target, GPA, and intake. From there, Lexie can recommend realistic countries, scholarships, universities, and application steps.";
}

async function chat(req, res) {
  const message = String(req.body?.message || "").trim();
  const history = normalizeHistory(req.body?.history);

  if (!message) {
    return res.status(400).json({
      success: false,
      message: "Message is required"
    });
  }

  if (typeof fetch !== "function") {
    return res.status(500).json({
      success: false,
      message: "Backend Node.js version must support fetch. Use Node.js 18 or newer."
    });
  }

  const apiKey = process.env.OPENAI_API_KEY;
  if (isPlaceholderKey(apiKey)) {
    return res.json({
      success: true,
      message: "Local advisor answer generated",
      data: {
        answer: localAdvisorAnswer(message),
        source: "local_fallback"
      }
    });
  }

  try {
    const openAiResponse = await fetch("https://api.openai.com/v1/chat/completions", {
      method: "POST",
      headers: {
        Authorization: `Bearer ${apiKey}`,
        "Content-Type": "application/json"
      },
      body: JSON.stringify({
        model: process.env.OPENAI_MODEL || "gpt-4o-mini",
        temperature: 0.7,
        max_tokens: 700,
        messages: [
          { role: "system", content: systemPrompt },
          ...history,
          { role: "user", content: message }
        ]
      })
    });

    const data = await openAiResponse.json().catch(() => ({}));

    if (!openAiResponse.ok) {
      return res.json({
        success: true,
        message: extractOpenAiError(data),
        data: {
          answer: localAdvisorAnswer(message),
          source: "local_fallback"
        }
      });
    }

    const answer = data?.choices?.[0]?.message?.content?.trim();
    if (!answer) {
      return res.status(502).json({
        success: false,
        message: "OpenAI returned an empty answer"
      });
    }

    return res.json({
      success: true,
      message: "AI answer generated",
      data: { answer }
    });
  } catch (error) {
    return res.json({
      success: true,
      message: `Cannot reach OpenAI: ${error.message}`,
      data: {
        answer: localAdvisorAnswer(message),
        source: "local_fallback"
      }
    });
  }
}

module.exports = { chat };
