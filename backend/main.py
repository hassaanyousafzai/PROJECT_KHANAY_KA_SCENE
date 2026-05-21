"""
PROJECT KHANAY KA SCENE
AI Home Food Companion - FastAPI Backend

Homemade food, sorted.
"""
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from routers.chef import router as chef_router
from routers.customer import router as customer_router
from routers.booking import router as booking_router
from routers.provider import router as provider_router
from routers.ratings import router as ratings_router
from routers.logs import router as logs_router

app = FastAPI(
    title="PROJECT KHANAY KA SCENE",
    description="AI Home Food Companion - Connecting customers with home chefs in Pakistan",
    version="1.0.0",
)

# CORS middleware - allow all origins for hackathon
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Include routers
app.include_router(chef_router)
app.include_router(customer_router)
app.include_router(booking_router)
app.include_router(provider_router)
app.include_router(ratings_router)
app.include_router(logs_router)


@app.get("/api/health")
async def health_check():
    """Health check endpoint for Cloud Run."""
    return {
        "status": "ok",
        "project": "PROJECT KHANAY KA SCENE",
        "tagline": "Homemade food, sorted.",
    }


@app.get("/")
async def root():
    """Root endpoint."""
    return {
        "project": "PROJECT KHANAY KA SCENE",
        "tagline": "Homemade food, sorted.",
        "docs": "/docs",
        "health": "/api/health",
    }


if __name__ == "__main__":
    import uvicorn
    uvicorn.run("main:app", host="0.0.0.0", port=8000, reload=True)
