"""
Agent Logs Router
Endpoints for viewing agent traces and execution logs.
"""
from fastapi import APIRouter
from services.supabase_service import get_agent_logs

router = APIRouter(prefix="/api", tags=["Logs"])


@router.get("/logs/{request_id}")
async def get_logs(request_id: str):
    """
    Get agent trace and execution logs for a request.
    
    Output: {
        "request_id": "uuid",
        "agent_trace": [...],
        "execution_logs": [...]
    }
    """
    logs = get_agent_logs(request_id)
    
    # Format as agent trace
    agent_trace = []
    for log in logs:
        agent_trace.append({
            "agent": log.get("agent_name"),
            "input": log.get("input"),
            "output": log.get("output"),
            "action": log.get("action"),
            "timestamp": log.get("created_at"),
        })
    
    return {
        "request_id": request_id,
        "agent_trace": agent_trace,
        "total_steps": len(agent_trace),
    }
