import { useEffect, useState } from 'react'
import './App.css'

type Health = {
  status: string
  database: string
  postgres: string
  tables: number
}

type CheckState =
  | { kind: 'loading' }
  | { kind: 'ok'; health: Health }
  | { kind: 'error'; message: string }

// Calls the backend. The Vite proxy (vite.config.ts) forwards /api to localhost:8080.
async function fetchHealth(): Promise<CheckState> {
  try {
    const res = await fetch('/api/health')
    if (!res.ok) throw new Error(`Backend answered ${res.status}`)
    return { kind: 'ok', health: (await res.json()) as Health }
  } catch (err) {
    return {
      kind: 'error',
      message: err instanceof Error ? err.message : 'Unknown error',
    }
  }
}

function App() {
  const [state, setState] = useState<CheckState>({ kind: 'loading' })

  // Run the check once when the page opens (state already starts as "loading").
  useEffect(() => {
    let cancelled = false
    fetchHealth().then((result) => {
      if (!cancelled) setState(result)
    })
    return () => {
      cancelled = true
    }
  }, [])

  const check = () => {
    setState({ kind: 'loading' })
    fetchHealth().then(setState)
  }

  return (
    <main className="page">
      <h1>Whiteboard</h1>
      <p className="subtitle">Phase 0: checking that every piece is connected</p>

      <ul className="checks">
        <li className="ok">React + Vite are running (you are looking at it)</li>

        {state.kind === 'loading' && <li>Calling Spring Boot at /api/health…</li>}

        {state.kind === 'ok' && (
          <>
            <li className="ok">Spring Boot answered: {state.health.status}</li>
            <li className={state.health.database === 'up' ? 'ok' : 'bad'}>
              PostgreSQL is {state.health.database} ({state.health.postgres})
            </li>
            <li className={state.health.tables > 0 ? 'ok' : 'bad'}>
              Flyway created {state.health.tables} tables
            </li>
          </>
        )}

        {state.kind === 'error' && (
          <li className="bad">
            Could not reach the backend: {state.message}. Is Spring Boot running on port 8080,
            and is the database container up?
          </li>
        )}
      </ul>

      <button type="button" onClick={check}>
        Check again
      </button>
    </main>
  )
}

export default App
