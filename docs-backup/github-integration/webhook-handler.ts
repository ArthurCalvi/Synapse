// supabase/functions/github-webhook/index.ts
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'

const supabase = createClient(
  Deno.env.get('SUPABASE_URL')!,
  Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!
)

const SECRET = Deno.env.get('GH_WEBHOOK_SECRET')!
const enc = new TextEncoder()

async function verifySignature(body: string, signature: string | null): Promise<boolean> {
  if (!signature?.startsWith('sha256=')) return false
  
  const theirs = signature.slice(7)
  const key = await crypto.subtle.importKey(
    'raw',
    enc.encode(SECRET),
    { name: 'HMAC', hash: 'SHA-256' },
    false,
    ['sign']
  )
  
  const mac = await crypto.subtle.sign('HMAC', key, enc.encode(body))
  const ours = Array.from(new Uint8Array(mac))
    .map(b => b.toString(16).padStart(2, '0'))
    .join('')
  
  // Timing-safe comparison
  if (ours.length !== theirs.length) return false
  let result = 0
  for (let i = 0; i < ours.length; i++) {
    result |= ours.charCodeAt(i) ^ theirs.charCodeAt(i)
  }
  return result === 0
}

async function handleInstallation(payload: any) {
  const { installation, action } = payload
  
  if (action === 'created') {
    // New installation
    await supabase.from('github_installations').upsert({
      installation_id: installation.id,
      account_login: installation.account.login,
      account_type: installation.account.type,
      account_id: installation.account.id,
    })
    
    // Sync repositories
    if (installation.repository_selection === 'selected') {
      for (const repo of payload.repositories || []) {
        await syncRepository(installation.id, repo)
      }
    }
  } else if (action === 'deleted') {
    // Remove installation
    await supabase
      .from('github_installations')
      .delete()
      .eq('installation_id', installation.id)
  }
}

async function handleInstallationRepositories(payload: any) {
  const { installation, repositories_added, repositories_removed, action } = payload
  
  // Get installation record
  const { data: inst } = await supabase
    .from('github_installations')
    .select('id')
    .eq('installation_id', installation.id)
    .single()
  
  if (!inst) return
  
  // Add new repositories
  for (const repo of repositories_added || []) {
    await syncRepository(inst.id, repo)
  }
  
  // Remove repositories
  for (const repo of repositories_removed || []) {
    await supabase
      .from('github_repositories')
      .delete()
      .eq('repo_id', repo.id)
  }
}

async function syncRepository(installationId: string, repo: any) {
  // Get installation UUID
  const { data: inst } = await supabase
    .from('github_installations')
    .select('id')
    .eq('installation_id', installationId)
    .single()
  
  if (!inst) return
  
  await supabase.from('github_repositories').upsert({
    installation_id: inst.id,
    repo_id: repo.id,
    full_name: repo.full_name,
    name: repo.name,
    private: repo.private || false,
    default_branch: repo.default_branch || 'main',
  })
}

Deno.serve(async (req) => {
  // Only accept POST
  if (req.method !== 'POST') {
    return new Response('Method not allowed', { status: 405 })
  }
  
  // Read body
  const body = await req.text()
  
  // Verify signature
  const signature = req.headers.get('X-Hub-Signature-256')
  const isValid = await verifySignature(body, signature)
  
  if (!isValid) {
    console.error('Invalid webhook signature')
    return new Response('Unauthorized', { status: 401 })
  }
  
  // Parse payload
  const payload = JSON.parse(body)
  const event = req.headers.get('X-GitHub-Event') || 'unknown'
  const deliveryId = req.headers.get('X-GitHub-Delivery') || crypto.randomUUID()
  
  // Log event
  await supabase.from('github_events').insert({
    event_type: event,
    delivery_id: deliveryId,
    payload,
    processed: false,
  })
  
  // Handle specific events
  try {
    switch (event) {
      case 'installation':
        await handleInstallation(payload)
        break
      case 'installation_repositories':
        await handleInstallationRepositories(payload)
        break
      case 'push':
        // Handle push events if needed
        console.log('Push event received:', payload.ref)
        break
      case 'issues':
        // Handle issue events if needed
        console.log('Issue event received:', payload.action)
        break
      case 'pull_request':
        // Handle PR events if needed
        console.log('PR event received:', payload.action)
        break
      default:
        console.log('Unhandled event type:', event)
    }
    
    // Mark as processed
    await supabase
      .from('github_events')
      .update({ processed: true })
      .eq('delivery_id', deliveryId)
    
  } catch (error) {
    console.error('Error processing webhook:', error)
    // Don't return error to GitHub, just log it
  }
  
  // Always return success to GitHub
  return new Response('ok', { status: 200 })
})