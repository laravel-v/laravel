export default function Welcome({ name }: { name: string }) {
  return (
    <main style={{ fontFamily: 'system-ui', padding: '4rem 2rem', textAlign: 'center' }}>
      <h1>Welcome to {name}</h1>
      <p>Laravel V + Inertia page served from <code>resources/js/pages/Welcome.tsx</code>.</p>
    </main>
  )
}
