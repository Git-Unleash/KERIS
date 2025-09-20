# backend_py/app.py
import os, math, csv
from pathlib import Path
from functools import lru_cache
from fastapi import FastAPI, HTTPException, Query
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from typing import Optional


# --- CORS (enhanced for Flutter mobile/web) ---
app = FastAPI(title="Medical API", version="2.0.0")
app.add_middleware(
    CORSMiddleware,
    allow_origins=[
        "http://192.168.137.164:3000",    # Nest/web app over LAN (UPDATED)
        "http://localhost:3000",          # local browser
        "http://10.0.2.2:3000",           # Android emulator via proxy
        "http://10.0.2.2:8000",           # Android emulator direct
        "http://127.0.0.1:3000",          # Alternative localhost
        "http://localhost:8080",          # Flutter web dev server
        "http://192.168.137.164:8080",    # Flutter web over LAN (UPDATED)
    ],
    allow_methods=["*"],
    allow_headers=["*"],
    allow_credentials=True,
)


# --- Health ---
@app.get("/health")
def health():
    return {"status": "ok", "version": "2.0.0", "features": ["multilingual", "speech_support"]}


# --- Enhanced Chat Models ---
class ChatReq(BaseModel):
    message: str
    language_code: Optional[str] = "en"


class RagQueryReq(BaseModel):
    text: str
    lat: Optional[float] = None
    lng: Optional[float] = None
    language_code: Optional[str] = "en"


# --- RAG Chat (imports from enhanced chat.py) ---
from chat import aanswer, aanswer_multilingual


@app.post("/chat")
async def chat(req: ChatReq):
    """Enhanced chat endpoint with multilingual support"""
    try:
        print(f"Received message: '{req.message}'")
        print(f"Language code: '{req.language_code}'")
        
        # Always use multilingual version to be safe
        if req.language_code and req.language_code != "en":
            print(f"Using multilingual response for: {req.language_code}")
            out = await aanswer_multilingual(req.message, req.language_code)
        else:
            print("Using English response")
            out = await aanswer(req.message)
        
        print(f"Response: {out[:100]}...")  # Print first 100 chars
        
        return {
            "answer": out, 
            "language": req.language_code,
            "status": "success"
        }
    except Exception as e:
        # Return JSON error instead of HTML
        error_messages = {
            "en": f"Chat processing error: {str(e)}",
            "hi": f"चैट प्रसंस्करण त्रुटि: {str(e)}",
            "ta": f"அரட்டை செயலாக்க பிழை: {str(e)}",
            "ml": f"ചാറ്റ് പ്രോസസിംഗ് പിശക്: {str(e)}",
            "te": f"చాట్ ప్రాసెసింగ్ లోపం: {str(e)}",
            "kn": f"ಚಾಟ್ ಪ್ರಕ್ರಿಯೆ ದೋಷ: {str(e)}",
        }
        error_msg = error_messages.get(req.language_code, error_messages["en"])
        raise HTTPException(
            status_code=500, 
            detail={
                "error": error_msg,
                "language": req.language_code,
                "status": "error"
            }
        )


@app.post("/rag/query")
async def rag_query(req: RagQueryReq):
    """Enhanced RAG endpoint for Flutter integration"""
    try:
        # Process with location and language context
        if req.language_code and req.language_code != "en":
            out = await aanswer_multilingual(req.text, req.language_code)
        else:
            out = await aanswer(req.text)
        
        # Mock hospital data for now - you can enhance this with actual hospital finding
        hospitals = []
        if req.lat and req.lng:
            # Use existing hospital finder logic
            hospital_data = nearest_hospitals_data(req.lat, req.lng, k=3, max_km=50)
            hospitals = hospital_data.get("results", [])
        
        return {
            "answer": out,
            "severity": "routine",  # You can enhance this with severity analysis
            "hospitals": hospitals,
            "language": req.language_code,
            "status": "success"
        }
    except Exception as e:
        raise HTTPException(
            status_code=500,
            detail={
                "error": f"RAG query error: {str(e)}",
                "language": req.language_code,
                "status": "error"
            }
        )


# --- Enhanced Hospital Finder ---
CSV_PATH = Path(__file__).with_name("data").joinpath("hospitals_awaz.csv")


@lru_cache(maxsize=1)
def load_hospitals():
    """Load and validate hospital CSV data"""
    try:
        with open(CSV_PATH, newline="", encoding="utf-8") as f:
            rd = csv.DictReader(f)
            headers = [h.strip() for h in rd.fieldnames or []]
            
            # Enhanced header mapping
            aliases = {
                "name": {"name","hospital","Hospital","Name","hospital_name","facility_name"},
                "lat": {"lat","latitude","Lat","LAT","Latitude","LATITUDE"},
                "lng": {"lng","longitude","Lon","LNG","LONG","Longitude","long","LONGITUDE"},
                "address": {"address","Address","addr","location","Location","ADDRESS"},
                "phone": {"phone","Phone","contact","Contact","phone_number","mobile","Mobile","PHONE"},
            }
            
            def find_key(kind):
                for h in headers:
                    if h in aliases[kind]:
                        return h
                return None

            k_name = find_key("name")
            k_lat = find_key("lat")
            k_lng = find_key("lng")
            k_addr = find_key("address")
            k_phone = find_key("phone")

            if not (k_lat and k_lng):
                raise HTTPException(
                    status_code=400,
                    detail={
                        "error": "CSV missing required latitude/longitude columns",
                        "headers": headers,
                        "required": ["lat/latitude", "lng/longitude"],
                        "status": "error"
                    }
                )

            rows, kept, skipped = [], 0, 0
            for r in rd:
                try:
                    lat_s = (r.get(k_lat) or "").strip()
                    lng_s = (r.get(k_lng) or "").strip()
                    if not lat_s or not lng_s:
                        skipped += 1
                        continue
                    
                    lat = float(lat_s)
                    lng = float(lng_s)
                    
                    # Validate coordinate ranges
                    if not (-90 <= lat <= 90) or not (-180 <= lng <= 180):
                        skipped += 1
                        continue
                    
                    rows.append({
                        "name": (r.get(k_name) or "Unknown Hospital").strip(),
                        "lat": lat,
                        "lng": lng,
                        "address": (r.get(k_addr) or "Address not available").strip(),
                        "phone": (r.get(k_phone) or "").strip(),
                    })
                    kept += 1
                except (ValueError, TypeError):
                    skipped += 1
            
            if not rows:
                raise HTTPException(
                    status_code=400,
                    detail={
                        "error": "No valid rows after parsing CSV",
                        "headers": headers,
                        "kept": kept,
                        "skipped": skipped,
                        "status": "error"
                    }
                )
            
            print(f"Loaded {kept} hospitals, skipped {skipped} invalid rows")
            return rows
            
    except FileNotFoundError:
        raise HTTPException(
            status_code=404,
            detail={
                "error": f"Hospital data file not found: {CSV_PATH}",
                "status": "error"
            }
        )
    except Exception as e:
        raise HTTPException(
            status_code=500,
            detail={
                "error": f"Error loading hospital data: {str(e)}",
                "status": "error"
            }
        )


def haversine_km(lat1, lon1, lat2, lon2):
    """Calculate distance between two points using Haversine formula"""
    R = 6371.0  # Earth's radius in km
    from math import radians, sin, cos, atan2, sqrt
    
    φ1, λ1, φ2, λ2 = map(radians, [lat1, lon1, lat2, lon2])
    dφ, dλ = φ2 - φ1, λ2 - λ1
    a = sin(dφ/2)**2 + cos(φ1) * cos(φ2) * sin(dλ/2)**2
    return 2 * R * atan2(sqrt(a), sqrt(1-a))


def nearest_hospitals_data(lat: float, lng: float, k: int = 3, max_km: float = 500):
    """Internal function for hospital data processing"""
    data = load_hospitals()
    scored = []
    
    for h in data:
        try:
            d = round(haversine_km(lat, lng, h["lat"], h["lng"]), 2)
            if d <= max_km:
                scored.append({
                    **h,
                    "distance_km": d,
                    "distanceKm": d,  # Flutter expects camelCase
                    "maps_url": f"https://maps.google.com/?q={h['lat']},{h['lng']}"
                })
        except Exception as e:
            print(f"Error calculating distance for hospital {h.get('name', 'Unknown')}: {e}")
            continue
    
    scored.sort(key=lambda x: x["distance_km"])
    return {"count": len(scored[:k]), "results": scored[:k]}


@app.get("/geo/nearest-hospitals")
def nearest_hospitals(
    lat: float = Query(..., description="Device latitude", ge=-90, le=90),
    lng: float = Query(..., description="Device longitude", ge=-180, le=180),
    k: int = Query(3, ge=1, le=10, description="Top K results"),
    max_km: float = Query(500, ge=1, le=10000, description="Max radius in km")
):
    """Find nearest hospitals with enhanced error handling"""
    try:
        result = nearest_hospitals_data(lat, lng, k, max_km)
        return {
            **result,
            "query": {"lat": lat, "lng": lng, "k": k, "max_km": max_km},
            "status": "success"
        }
    except HTTPException:
        raise  # Re-raise HTTP exceptions as-is
    except Exception as e:
        raise HTTPException(
            status_code=500,
            detail={
                "error": f"Error finding hospitals: {str(e)}",
                "status": "error"
            }
        )


# --- Additional endpoints for Flutter app ---
@app.get("/languages/supported")
def supported_languages():
    """Return supported languages for Flutter app"""
    return {
        "languages": [
            {"code": "en", "name": "English", "native": "English"},
            {"code": "hi", "name": "Hindi", "native": "हिंदी"},
            {"code": "ta", "name": "Tamil", "native": "தமிழ்"},
            {"code": "ml", "name": "Malayalam", "native": "മലയാളം"},
            {"code": "te", "name": "Telugu", "native": "తెలుగు"},
            {"code": "kn", "name": "Kannada", "native": "ಕನ್ನಡ"},
        ],
        "default": "en",
        "status": "success"
    }


# --- Error handlers ---
@app.exception_handler(404)
async def not_found_handler(request, exc):
    return {
        "error": "Endpoint not found",
        "status": "error",
        "detail": str(exc)
    }


@app.exception_handler(500)
async def internal_error_handler(request, exc):
    return {
        "error": "Internal server error",
        "status": "error",
        "detail": str(exc)
    }
