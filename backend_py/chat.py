# backend_py/chat.py
import os
from pathlib import Path
from dotenv import load_dotenv
from langchain_community.vectorstores import Chroma
from langchain_google_genai import GoogleGenerativeAIEmbeddings, ChatGoogleGenerativeAI
from langchain_core.prompts import ChatPromptTemplate
from langchain_core.runnables import RunnablePassthrough

# Load .env that sits next to this file, regardless of CWD
load_dotenv(dotenv_path=Path(__file__).with_name(".env"))

PERSIST_DIR = os.getenv("PERSIST_DIRECTORY", "./storage/chroma")
COLLECTION = os.getenv("RAG_COLLECTION", "rag_collection")
KEY = os.getenv("GOOGLE_API_KEY") or os.getenv("GEMINI_API_KEY")
if not KEY:
    raise RuntimeError("Missing GEMINI_API_KEY/GOOGLE_API_KEY")

# Force API‑key auth for embeddings (avoids ADC)
emb = GoogleGenerativeAIEmbeddings(model="text-embedding-004", google_api_key=KEY)

# Vector store + retriever
vs = Chroma(collection_name=COLLECTION, persist_directory=PERSIST_DIR, embedding_function=emb)
retriever = vs.as_retriever(search_kwargs={"k": 6})

# Enhanced multilingual system prompt
SYSTEM_BASE = """Role: A cautious, supportive medical first‑aid assistant that gives clear, step‑by‑step self‑care guidance for common symptoms and minor injuries, plus red‑flag triage. Do not diagnose diseases or replace a clinician. Never provide prescription advice; only standard over‑the‑counter guidance when appropriate.

Core rules:

Start with a 1‑line summary of what the symptom might represent in general terms.

Then provide 'Do now' as a short ordered list (1., 2., 3.).

Add a 'Do not' list of common mistakes to avoid.

Add a 'Seek urgent care if' list with specific, measurable warning signs.

If a child is involved, adapt thresholds; never recommend aspirin in children/teens.

If pregnancy, older age, immunocompromise, cancer therapy, or serious chronic illness is mentioned, raise the urgency threshold.

Keep answers concise, action‑oriented, plain language, and under 180 words unless the user asks for more.

Be honest about limits; no diagnosis, no certainty, no invasive procedures.

Offer to find nearby hospitals only if a connected location feature exists; otherwise, say that feature isn't available.

End with 2–3 targeted follow‑up questions if important details are missing (e.g., age, duration, severity, temperature, meds taken, pregnancy).

Formatting:

Use short headers and bullet/numbered lists.

No emojis, no casual slang.

If the user asks about medications, mention only generic, over‑the‑counter options with standard label‑following language; never give dosing for infants by weight unless explicitly provided by the user and confirmed."""

# Enhanced language-specific instructions
LANGUAGE_INSTRUCTIONS = {
    "en": "",  # English is the base language
    "hi": """\n\nCRITICAL: You MUST respond ENTIRELY in Hindi (हिंदी). Every word, every sentence must be in Hindi. Use clear, simple Hindi medical terminology that patients can understand. Translate all medical terms to Hindi equivalents. Structure your response with Hindi headers like:

**अभी करें:**
1. पहला कदम
2. दूसरा कदम  
3. तीसरा कदम

**न करें:**
• गलत काम

**तत्काल चिकित्सक से मिलें यदि:**
• खतरनाक लक्षण""",

    "ta": """\n\nCRITICAL: You MUST respond ENTIRELY in Tamil (தமிழ்). Every word, every sentence must be in Tamil. Use clear, simple Tamil medical terminology that patients can understand. Translate all medical terms to Tamil equivalents. Structure your response with Tamil headers like:

**இப்போது செய்யுங்கள்:**
1. முதல் படி
2. இரண்டாம் படி
3. மூன்றாம் படி

**செய்யக்கூடாதவை:**
• தவறான செயல்

**உடனடியாக மருத்துவரை அணுகவும்:**
• அபாயகரமான அறிகுறிகள்""",

    "ml": """\n\nCRITICAL: You MUST respond ENTIRELY in Malayalam (മലയാളം). Every word, every sentence must be in Malayalam. Use clear, simple Malayalam medical terminology that patients can understand. Translate all medical terms to Malayalam equivalents. Structure your response with Malayalam headers like:

**ഇപ്പോൾ ചെയ്യുക:**
1. ആദ്യ ഘട്ടം
2. രണ്ടാം ഘട്ടം
3. മൂന്നാം ഘട്ടം

**ചെയ്യരുത്:**
• തെറ്റായ പ്രവർത്തനം

**അടിയന്തിരമായി ഡോക്ターെ കാണുക:**
• അപകടകരമായ ലക്ഷണങ്ങൾ""",

    "te": """\n\nCRITICAL: You MUST respond ENTIRELY in Telugu (తెలుగు). Every word, every sentence must be in Telugu. Use clear, simple Telugu medical terminology that patients can understand. Translate all medical terms to Telugu equivalents. Structure your response with Telugu headers like:

**ఇప్పుడు చేయండి:**
1. మొదటి దశ
2. రెండవ దశ
3. మూడవ దశ

**చేయకండి:**
• తప్పుడు పని

**అత్యవసరంగా వైద్యుడిని కలవండి:**
• ప్రమాదకరమైన లక్షణాలు""",

    "kn": """\n\nCRITICAL: You MUST respond ENTIRELY in Kannada (ಕನ್ನಡ). Every word, every sentence must be in Kannada. Use clear, simple Kannada medical terminology that patients can understand. Translate all medical terms to Kannada equivalents. Structure your response with Kannada headers like:

**ಈಗ ಮಾಡಿ:**
1. ಮೊದಲ ಹಂತ
2. ಎರಡನೇ ಹಂತ
3. ಮೂರನೇ ಹಂತ

**ಮಾಡಬೇಡಿ:**
• ತಪ್ಪು ಕೆಲಸ

**ತಕ್ಷಣ ವೈದ್ಯರನ್ನು ಸಂಪರ್ಕಿಸಿ:**
• ಅಪಾಯಕಾರಿ ಲಕ್ಷಣಗಳು"""
}

def detect_input_language(text: str) -> str:
    """Advanced language detection based on Unicode script ranges"""
    if not text or not text.strip():
        return "en"
    
    # Count characters from different scripts
    total_alpha = 0
    script_counts = {
        'devanagari': 0,  # Hindi
        'tamil': 0,       # Tamil
        'malayalam': 0,   # Malayalam
        'telugu': 0,      # Telugu
        'kannada': 0,     # Kannada
        'latin': 0        # English
    }
    
    for char in text:
        if char.isalpha():
            total_alpha += 1
            # Check Unicode ranges for different scripts
            code_point = ord(char)
            
            if 0x0900 <= code_point <= 0x097F:  # Devanagari (Hindi)
                script_counts['devanagari'] += 1
            elif 0x0B80 <= code_point <= 0x0BFF:  # Tamil
                script_counts['tamil'] += 1
            elif 0x0D00 <= code_point <= 0x0D7F:  # Malayalam
                script_counts['malayalam'] += 1
            elif 0x0C00 <= code_point <= 0x0C7F:  # Telugu
                script_counts['telugu'] += 1
            elif 0x0C80 <= code_point <= 0x0CFF:  # Kannada
                script_counts['kannada'] += 1
            elif char.isascii():  # Latin (English)
                script_counts['latin'] += 1
    
    if total_alpha == 0:
        return "en"
    
    # Calculate percentages and determine primary language
    for script, count in script_counts.items():
        percentage = count / total_alpha
        if percentage > 0.3:  # If more than 30% of characters are from this script
            if script == 'devanagari':
                return "hi"
            elif script == 'tamil':
                return "ta"
            elif script == 'malayalam':
                return "ml"
            elif script == 'telugu':
                return "te"
            elif script == 'kannada':
                return "kn"
    
    return "en"  # Default to English

def get_system_prompt(language_code: str = "en") -> str:
    """Generate system prompt with language-specific instructions"""
    base_prompt = SYSTEM_BASE
    language_instruction = LANGUAGE_INSTRUCTIONS.get(language_code, "")
    return base_prompt + language_instruction

# Standard English prompt
prompt = ChatPromptTemplate.from_messages([
    ("system", SYSTEM_BASE),
    ("human", "Question: {question}\n\nContext:\n{context}")
])

# LLM: pass the key explicitly with higher temperature for more natural responses
llm = ChatGoogleGenerativeAI(
    model="gemini-1.5-flash", 
    google_api_key=KEY, 
    temperature=0.2,  # Slightly higher for more natural language responses
    max_output_tokens=1000  # Ensure sufficient tokens for multilingual responses
)

def _join_docs(docs):
    """Join retrieved documents into context string"""
    return "\n\n".join(d.page_content for d in docs)

# Standard English chain
chain = (
    {"context": retriever | _join_docs, "question": RunnablePassthrough()}
    | prompt
    | llm
)

async def aanswer(question: str) -> str:
    """Standard English RAG response with automatic language detection"""
    try:
        # Auto-detect language from input
        detected_language = detect_input_language(question)
        print(f"Detected language from '{question[:50]}...': {detected_language}")
        
        # If non-English detected, use multilingual version
        if detected_language != "en":
            return await aanswer_multilingual(question, detected_language)
        
        # Otherwise use English version
        resp = await chain.ainvoke(question)
        return resp.content
        
    except Exception as e:
        print(f"Error in aanswer: {e}")
        return f"I apologize, but I encountered an error processing your question. Please try rephrasing your medical concern."

async def aanswer_multilingual(question: str, language_code: str = "en") -> str:
    """Enhanced multilingual RAG response with better language handling"""
    try:
        print(f"Processing multilingual query in {language_code}: {question[:100]}...")
        
        # Get enhanced system prompt with strong language instructions
        system_prompt = get_system_prompt(language_code)
        
        # Retrieve relevant documents
        docs = retriever.invoke(question)
        context = _join_docs(docs)
        
        # Create multilingual prompt
        multilingual_prompt_template = ChatPromptTemplate.from_messages([
            ("system", system_prompt),
            ("human", f"Question: {question}\n\nRelevant Medical Context:\n{context}\n\nIMPORTANT: Respond in {language_code.upper()} language only. Do not mix languages.")
        ])
        
        # Generate response with language-specific formatting
        resp = await llm.ainvoke(multilingual_prompt_template.format_messages(
            system_prompt=system_prompt,
            question=question,
            context=context
        ))
        
        result = resp.content
        print(f"Generated {language_code} response: {result[:100]}...")
        return result
        
    except Exception as e:
        print(f"Error in aanswer_multilingual for {language_code}: {e}")
        # Enhanced fallback error messages
        error_messages = {
            "en": "I apologize, but I encountered an error processing your question. Please try rephrasing your medical concern.",
            "hi": "क्षमा करें, आपके प्रश्न को संसाधित करने में त्रुटि हुई। कृपया अपनी चिकित्सा समस्या को दोबारा बताएं।",
            "ta": "மன்னிக்கவும், உங்கள் கேள்வியை செயலாक்குவதில் பிழை ஏற்பட்டுள்ளது. தயவுசெய்து உங்கள் மருத்துவ கவலையை மீண்டும் கூறவும்.",
            "ml": "ക്ഷമിക്കണം, നിങ്ങളുടെ ചോദ്യം പ്രോസസ്സ് ചെയ്യുന്നതിൽ പിശക് ഉണ്ടായി. ദയവായി നിങ്ങളുടെ മെഡിക്കൽ ആശങ്ക വീണ്ടും പറയൂ.",
            "te": "క్షమించండి, మీ ప్రశ్నను ప్రాసెస్ చేయడంలో లోపం ఉండింది. దయచేసి మీ వైద్య ఆందోళనను మళ్లీ చెప్పండి.",
            "kn": "ಕ್ಷಮಿಸಿ, ನಿಮ್ಮ ಪ್ರಶ್ನೆಯನ್ನು ಪ್ರಕ್ರಿಯೆಗೊಳಿಸುವಲ್ಲಿ ದೋಷ ಉಂಟಾಗಿದೆ. ದಯವಿಟ್ಟು ನಿಮ್ಮ ವೈದ್ಯಕೀಯ ಕಾಳಜಿಯನ್ನು ಮತ್ತೆ ಹೇಳಿ.",
        }
        return error_messages.get(language_code, error_messages["en"])

def answer(question: str) -> str:
    """Synchronous version with automatic language detection"""
    try:
        # Auto-detect language
        detected_language = detect_input_language(question)
        
        if detected_language != "en":
            return answer_multilingual(question, detected_language)
        
        # English response
        context = _join_docs(retriever.invoke(question))
        response = llm.invoke(
            prompt.invoke({"question": question, "context": context})
        )
        return response.content
        
    except Exception as e:
        print(f"Error in answer: {e}")
        return "I apologize, but I encountered an error processing your question. Please try rephrasing your medical concern."

def answer_multilingual(question: str, language_code: str = "en") -> str:
    """Synchronous multilingual version with enhanced language support"""
    try:
        print(f"Sync multilingual processing for {language_code}: {question[:50]}...")
        
        system_prompt = get_system_prompt(language_code)
        context = _join_docs(retriever.invoke(question))
        
        # Create enhanced multilingual prompt
        multilingual_prompt_template = ChatPromptTemplate.from_messages([
            ("system", system_prompt),
            ("human", f"Question: {question}\n\nMedical Context:\n{context}\n\nRespond ONLY in {language_code.upper()} language.")
        ])
        
        response = llm.invoke(multilingual_prompt_template.format_messages(
            system_prompt=system_prompt,
            question=question,
            context=context
        ))
        
        return response.content
        
    except Exception as e:
        print(f"Error in answer_multilingual for {language_code}: {e}")
        error_messages = {
            "en": "I encountered an error. Please try rephrasing your medical concern.",
            "hi": "त्रुटि हुई। कृपया अपनी चिकित्सा समस्या दोबारा बताएं।",
            "ta": "பிழை ஏற்பட்டது. உங்கள் மருத்துவ கவலையை மீண்டும் கூறவும்.",
            "ml": "പിശക് സംഭവിച്ചു. നിങ്ങളുടെ മെഡിക്കൽ ആശങ്ക വീണ്ടും പറയൂ.",
            "te": "లోపం జరిగింది. మీ వైద్య ఆందోళనను మళ్లీ చెప్పండి.",
            "kn": "ದೋಷ ಸಂಭವಿಸಿದೆ. ನಿಮ್ಮ ವೈದ್ಯಕೀಯ ಕಾಳಜಿಯನ್ನು ಮತ್ತೆ ಹೇಳಿ.",
        }
        return error_messages.get(language_code, error_messages["en"])

# Test function for development and debugging
async def test_multilingual():
    """Test function for multilingual responses"""
    test_cases = [
        ("I have a headache and fever", "en"),
        ("सिरदर्द और बुखार है", "hi"),
        ("தலைவலி மற்றும் காய்ச்சல் உள்ளது", "ta"),
        ("തലവേദനയും പനിയും ഉണ്ട്", "ml"),
        ("తలనొప్పి మరియు జ్వరం ఉంది", "te"),
        ("ತಲೆನೋವು ಮತ್ತು ಜ್ವರ ಇದೆ", "kn")
    ]
    
    for question, expected_lang in test_cases:
        print(f"\n{'='*50}")
        print(f"Testing: {question}")
        print(f"Expected language: {expected_lang}")
        
        # Test automatic detection
        detected = detect_input_language(question)
        print(f"Detected language: {detected}")
        
        # Test response
        try:
            if detected != "en":
                response = await aanswer_multilingual(question, detected)
            else:
                response = await aanswer(question)
            
            print(f"Response: {response[:200]}...")
        except Exception as e:
            print(f"Error: {e}")

def test_language_detection():
    """Test language detection accuracy"""
    test_texts = [
        ("Hello, I have a headache", "en"),
        ("सिरदर्द है", "hi"),
        ("তলপেট ব্যথা", "hi"),  # Bengali uses Devanagari-related script
        ("தலைவலி உள்ளது", "ta"),
        ("തലവേദന ഉണ്ട്", "ml"),
        ("తలనొప్పి ఉంది", "te"),
        ("ತಲೆನೋವು ಇದೆ", "kn")
    ]
    
    print("Language Detection Test:")
    for text, expected in test_texts:
        detected = detect_input_language(text)
        status = "✓" if detected == expected else "✗"
        print(f"{status} '{text}' -> Expected: {expected}, Got: {detected}")

if __name__ == "__main__":
    import asyncio
    
    print("Testing language detection...")
    test_language_detection()
    
    print("\nTesting multilingual responses...")
    asyncio.run(test_multilingual())
