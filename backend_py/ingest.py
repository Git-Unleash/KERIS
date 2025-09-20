# backend_py/ingest.py
import os, glob, json
from pathlib import Path
from typing import List, Tuple, Dict, Optional
from dotenv import load_dotenv
from langchain.text_splitter import RecursiveCharacterTextSplitter
from langchain_core.documents import Document
from langchain_community.vectorstores import Chroma
from langchain_google_genai import GoogleGenerativeAIEmbeddings

# Load .env that sits next to this file, regardless of CWD
load_dotenv(dotenv_path=Path(__file__).with_name(".env"))

DATA_DIR = os.getenv("RAG_DATA_DIR", "./data")
PERSIST_DIR = os.getenv("PERSIST_DIRECTORY", "./storage/chroma")
COLLECTION = os.getenv("RAG_COLLECTION", "rag_collection")

# Read either variable; use the Google-specific kwarg name below
API_KEY = os.getenv("GOOGLE_API_KEY") or os.getenv("GEMINI_API_KEY")
if not API_KEY:
    raise RuntimeError("Missing GOOGLE_API_KEY/GEMINI_API_KEY")

# Enhanced file patterns for medical data
SUPPORTED_EXTENSIONS = {
    "*.md": "markdown",
    "*.txt": "text", 
    "*.json": "json",
    "*.csv": "csv"
}

# Language-specific chunk sizes for better context preservation
LANGUAGE_CHUNK_SIZES = {
    "en": {"chunk_size": 800, "chunk_overlap": 120},
    "hi": {"chunk_size": 1000, "chunk_overlap": 150},  # Hindi needs more characters
    "ta": {"chunk_size": 1000, "chunk_overlap": 150},  # Tamil script
    "ml": {"chunk_size": 1000, "chunk_overlap": 150},  # Malayalam script
    "te": {"chunk_size": 1000, "chunk_overlap": 150},  # Telugu script
    "kn": {"chunk_size": 1000, "chunk_overlap": 150},  # Kannada script
}

def detect_language(text: str) -> str:
    """Simple language detection based on script characteristics"""
    # Count characters from different scripts
    latin_chars = sum(1 for c in text if c.isascii() and c.isalpha())
    devanagari_chars = sum(1 for c in text if '\u0900' <= c <= '\u097F')  # Hindi
    tamil_chars = sum(1 for c in text if '\u0B80' <= c <= '\u0BFF')       # Tamil
    malayalam_chars = sum(1 for c in text if '\u0D00' <= c <= '\u0D7F')   # Malayalam
    telugu_chars = sum(1 for c in text if '\u0C00' <= c <= '\u0C7F')      # Telugu
    kannada_chars = sum(1 for c in text if '\u0C80' <= c <= '\u0CFF')     # Kannada
    
    total_chars = len([c for c in text if c.isalpha()])
    if total_chars == 0:
        return "en"
    
    # Determine primary language
    if devanagari_chars / total_chars > 0.3:
        return "hi"
    elif tamil_chars / total_chars > 0.3:
        return "ta"
    elif malayalam_chars / total_chars > 0.3:
        return "ml"
    elif telugu_chars / total_chars > 0.3:
        return "te"
    elif kannada_chars / total_chars > 0.3:
        return "kn"
    else:
        return "en"

def load_texts() -> List[Tuple[str, str, Dict]]:
    """Load texts with enhanced metadata including language detection"""
    docs = []
    
    # Load different file types
    for pattern, file_type in SUPPORTED_EXTENSIONS.items():
        paths = glob.glob(os.path.join(DATA_DIR, pattern))
        
        for path in paths:
            try:
                filename = os.path.basename(path)
                print(f"Processing: {filename}")
                
                if file_type == "json":
                    content, metadata = load_json_file(path)
                elif file_type == "csv":
                    content, metadata = load_csv_file(path)
                else:
                    with open(path, "r", encoding="utf-8") as f:
                        content = f.read()
                    metadata = {"file_type": file_type}
                
                if content.strip():  # Only process non-empty files
                    # Detect language
                    language = detect_language(content)
                    
                    # Enhanced metadata
                    enhanced_metadata = {
                        "source": filename,
                        "file_path": path,
                        "language": language,
                        "file_size": len(content),
                        **metadata
                    }
                    
                    docs.append((filename, content, enhanced_metadata))
                    print(f"  - Loaded {len(content)} characters, detected language: {language}")
                else:
                    print(f"  - Skipped empty file: {filename}")
                    
            except Exception as e:
                print(f"Error loading {path}: {e}")
                continue
    
    return docs

def load_json_file(path: str) -> Tuple[str, Dict]:
    """Load JSON files and extract text content"""
    with open(path, "r", encoding="utf-8") as f:
        data = json.load(f)
    
    # Extract text content from various JSON structures
    content = ""
    metadata = {"file_type": "json"}
    
    if isinstance(data, dict):
        # Handle medical knowledge JSON format
        if "medical_conditions" in data:
            for condition in data["medical_conditions"]:
                content += f"Condition: {condition.get('name', '')}\n"
                content += f"Symptoms: {condition.get('symptoms', '')}\n"
                content += f"Treatment: {condition.get('treatment', '')}\n\n"
        
        # Handle FAQ format
        elif "faqs" in data or "questions" in data:
            faqs = data.get("faqs") or data.get("questions", [])
            for faq in faqs:
                content += f"Q: {faq.get('question', '')}\n"
                content += f"A: {faq.get('answer', '')}\n\n"
        
        # Generic key-value extraction
        else:
            for key, value in data.items():
                if isinstance(value, str):
                    content += f"{key}: {value}\n"
                elif isinstance(value, list):
                    content += f"{key}: {', '.join(map(str, value))}\n"
    
    elif isinstance(data, list):
        # Handle array of objects
        for item in data:
            if isinstance(item, dict):
                for key, value in item.items():
                    if isinstance(value, str):
                        content += f"{value}\n"
    
    return content, metadata

def load_csv_file(path: str) -> Tuple[str, Dict]:
    """Load CSV files (like hospital data) and convert to text"""
    import csv
    content = ""
    metadata = {"file_type": "csv"}
    
    try:
        with open(path, "r", encoding="utf-8") as f:
            reader = csv.DictReader(f)
            for row in reader:
                # Convert CSV row to readable text
                row_text = " | ".join([f"{k}: {v}" for k, v in row.items() if v])
                content += row_text + "\n"
        
        metadata["csv_processed"] = True
    except Exception as e:
        print(f"Error processing CSV {path}: {e}")
        metadata["csv_error"] = str(e)
    
    return content, metadata

def create_chunks(filename: str, content: str, metadata: Dict) -> List[Document]:
    """Create chunks with language-aware splitting"""
    language = metadata.get("language", "en")
    chunk_config = LANGUAGE_CHUNK_SIZES.get(language, LANGUAGE_CHUNK_SIZES["en"])
    
    splitter = RecursiveCharacterTextSplitter(
        chunk_size=chunk_config["chunk_size"],
        chunk_overlap=chunk_config["chunk_overlap"],
        separators=["\n\n", "\n", ". ", "। ", "? ", "؟ ", "! ", "| ", " "],  # Multi-language separators
    )
    
    chunks = splitter.split_text(content)
    docs = []
    
    for i, chunk in enumerate(chunks):
        if chunk.strip():  # Skip empty chunks
            chunk_metadata = {
                **metadata,
                "chunk_id": i,
                "total_chunks": len(chunks),
                "chunk_size": len(chunk)
            }
            docs.append(Document(page_content=chunk, metadata=chunk_metadata))
    
    return docs

def initialize_vector_store(documents: List[Document]) -> Chroma:
    """Initialize vector store with better error handling"""
    try:
        # Ensure persist directory exists
        os.makedirs(PERSIST_DIR, exist_ok=True)
        
        print(f"Initializing embeddings with model: text-embedding-004")
        embeddings = GoogleGenerativeAIEmbeddings(
            model="text-embedding-004",
            google_api_key=API_KEY,
        )
        
        print(f"Creating vector store with {len(documents)} documents...")
        vs = Chroma.from_documents(
            documents,
            embedding=embeddings,
            collection_name=COLLECTION,
            persist_directory=PERSIST_DIR,
        )
        
        # Explicit persist for compatibility
        try:
            vs.persist()
            print(f"Vector store persisted to: {PERSIST_DIR}")
        except AttributeError:
            print("Persistence handled automatically by newer Chroma version")
        
        return vs
        
    except Exception as e:
        print(f"Error initializing vector store: {e}")
        raise

def generate_ingestion_report(documents: List[Document]) -> None:
    """Generate a summary report of the ingestion process"""
    if not documents:
        print("No documents to report on.")
        return
    
    # Collect statistics
    total_docs = len(documents)
    languages = {}
    file_types = {}
    sources = {}
    
    for doc in documents:
        lang = doc.metadata.get("language", "unknown")
        file_type = doc.metadata.get("file_type", "unknown")
        source = doc.metadata.get("source", "unknown")
        
        languages[lang] = languages.get(lang, 0) + 1
        file_types[file_type] = file_types.get(file_type, 0) + 1
        sources[source] = sources.get(source, 0) + 1
    
    print("\n" + "="*50)
    print("INGESTION SUMMARY REPORT")
    print("="*50)
    print(f"Total chunks created: {total_docs}")
    print(f"Collection name: {COLLECTION}")
    print(f"Persist directory: {PERSIST_DIR}")
    
    print(f"\nLanguage distribution:")
    for lang, count in sorted(languages.items()):
        print(f"  {lang}: {count} chunks")
    
    print(f"\nFile type distribution:")
    for ftype, count in sorted(file_types.items()):
        print(f"  {ftype}: {count} chunks")
    
    print(f"\nSource files processed:")
    for source, count in sorted(sources.items()):
        print(f"  {source}: {count} chunks")
    
    print("="*50)

def main():
    """Enhanced main function with better error handling and reporting"""
    print(f"Starting data ingestion from: {DATA_DIR}")
    print(f"Target collection: {COLLECTION}")
    print(f"Persist directory: {PERSIST_DIR}")
    
    # Check if data directory exists
    if not os.path.exists(DATA_DIR):
        print(f"Error: Data directory {DATA_DIR} does not exist!")
        print("Create the directory and add .md, .txt, .json, or .csv files")
        return
    
    # Load all text files
    file_data = load_texts()
    if not file_data:
        print(f"No supported files found in {DATA_DIR}")
        print(f"Supported formats: {list(SUPPORTED_EXTENSIONS.keys())}")
        return
    
    print(f"\nFound {len(file_data)} files to process")
    
    # Process all files into chunks
    all_documents = []
    for filename, content, metadata in file_data:
        chunks = create_chunks(filename, content, metadata)
        all_documents.extend(chunks)
        print(f"Created {len(chunks)} chunks from {filename}")
    
    if not all_documents:
        print("No valid chunks created from the files")
        return
    
    # Initialize vector store
    try:
        vs = initialize_vector_store(all_documents)
        print(f"\n✅ Successfully ingested {len(all_documents)} chunks")
        
        # Generate and display report
        generate_ingestion_report(all_documents)
        
    except Exception as e:
        print(f"\n❌ Ingestion failed: {e}")
        raise

def test_retrieval():
    """Test function to verify the ingestion worked"""
    print("\nTesting retrieval...")
    try:
        embeddings = GoogleGenerativeAIEmbeddings(
            model="text-embedding-004",
            google_api_key=API_KEY,
        )
        
        vs = Chroma(
            collection_name=COLLECTION,
            persist_directory=PERSIST_DIR,
            embedding_function=embeddings
        )
        
        # Test query
        test_query = "headache treatment"
        results = vs.similarity_search(test_query, k=3)
        
        print(f"Test query: '{test_query}'")
        print(f"Retrieved {len(results)} results:")
        
        for i, doc in enumerate(results, 1):
            print(f"\n{i}. Source: {doc.metadata.get('source', 'Unknown')}")
            print(f"   Language: {doc.metadata.get('language', 'Unknown')}")
            print(f"   Content: {doc.page_content[:200]}...")
    
    except Exception as e:
        print(f"Retrieval test failed: {e}")

if __name__ == "__main__":
    try:
        main()
        
        # Optionally test retrieval
        test_response = input("\nWould you like to test retrieval? (y/n): ").strip().lower()
        if test_response == 'y':
            test_retrieval()
            
    except KeyboardInterrupt:
        print("\n\nIngestion interrupted by user")
    except Exception as e:
        print(f"\n\nFatal error: {e}")
        raise
