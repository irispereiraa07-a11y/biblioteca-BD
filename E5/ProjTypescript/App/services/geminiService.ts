import { GoogleGenAI } from "@google/genai";

const apiKey = process.env.API_KEY || ''; 

// We handle the case where API key might be missing gracefully in the UI
const ai = apiKey ? new GoogleGenAI({ apiKey }) : null;

export const getGeminiResponse = async (prompt: string): Promise<string> => {
  if (!ai) {
    return "A chave da API do Gemini não está configurada. Por favor, configure a variável de ambiente API_KEY.";
  }

  try {
    const response = await ai.models.generateContent({
      model: 'gemini-2.5-flash',
      contents: prompt,
      config: {
        systemInstruction: "Você é um bibliotecário virtual assistente de uma universidade. Ajude os usuários a encontrar livros, sugira leituras baseadas em tópicos acadêmicos e explique termos literários. Seja conciso, educado e use formatação Markdown quando útil.",
      }
    });
    
    return response.text || "Desculpe, não consegui processar sua solicitação no momento.";
  } catch (error) {
    console.error("Erro ao chamar Gemini:", error);
    return "Ocorreu um erro ao comunicar com o assistente virtual.";
  }
};