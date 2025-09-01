// supabase/functions/github-setup/index.ts
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'
import { App } from 'https://esm.sh/octokit@3'

const supabase = createClient(
  Deno.env.get('SUPABASE_URL')!,
  Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!
)

const app = new App({
  appId: Number(Deno.env.get('GH_APP_ID')!),
  privateKey: (Deno.env.get('GH_PRIVATE_KEY') || '').replace(/\\n/g, '\n'),
})

Deno.serve(async (req) => {
  const url = new URL(req.url)
  const installationId = url.searchParams.get('installation_id')
  const setupAction = url.searchParams.get('setup_action')
  const state = url.searchParams.get('state') // Optional: user ID or session ID
  
  if (!installationId) {
    return new Response('Missing installation_id', { status: 400 })
  }
  
  try {
    // Get installation details from GitHub
    const octokit = await app.getInstallationOctokit(Number(installationId))
    
    // Get installation info
    const { data: installation } = await octokit.request('GET /installation', {
      headers: {
        'X-GitHub-Api-Version': '2022-11-28',
      },
    })
    
    // Store installation in database
    const { data: dbInstall, error: installError } = await supabase
      .from('github_installations')
      .upsert({
        installation_id: Number(installationId),
        account_login: installation.account.login,
        account_type: installation.account.type,
        account_id: installation.account.id,
      })
      .select()
      .single()
    
    if (installError) {
      console.error('Error storing installation:', installError)
      return new Response('Error storing installation', { status: 500 })
    }
    
    // Get accessible repositories
    const { data: repos } = await octokit.request('GET /installation/repositories', {
      per_page: 100,
      headers: {
        'X-GitHub-Api-Version': '2022-11-28',
      },
    })
    
    // Store repositories
    for (const repo of repos.repositories) {
      await supabase.from('github_repositories').upsert({
        installation_id: dbInstall.id,
        repo_id: repo.id,
        full_name: repo.full_name,
        name: repo.name,
        private: repo.private || false,
        default_branch: repo.default_branch || 'main',
      })
    }
    
    // Create success HTML response
    const html = `
      <!DOCTYPE html>
      <html lang="en">
      <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Synapse - GitHub App Installed</title>
        <style>
          body {
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
            max-width: 600px;
            margin: 100px auto;
            padding: 20px;
            text-align: center;
          }
          .success {
            background: #10b981;
            color: white;
            padding: 12px 20px;
            border-radius: 8px;
            display: inline-block;
            margin: 20px 0;
          }
          .info {
            background: #f3f4f6;
            padding: 20px;
            border-radius: 8px;
            margin: 20px 0;
            text-align: left;
          }
          .repo-list {
            max-height: 300px;
            overflow-y: auto;
            text-align: left;
          }
          .repo-item {
            padding: 8px;
            border-bottom: 1px solid #e5e7eb;
          }
          button {
            background: #3b82f6;
            color: white;
            border: none;
            padding: 12px 24px;
            border-radius: 6px;
            cursor: pointer;
            font-size: 16px;
          }
          button:hover {
            background: #2563eb;
          }
        </style>
      </head>
      <body>
        <h1>✅ GitHub App Installed Successfully!</h1>
        
        <div class="success">
          Installation ID: ${installationId}
        </div>
        
        <div class="info">
          <strong>Account:</strong> ${installation.account.login} (${installation.account.type})<br>
          <strong>Repository Access:</strong> ${installation.repository_selection}<br>
          <strong>Repositories Found:</strong> ${repos.repositories.length}
        </div>
        
        <div class="info">
          <strong>Available Repositories:</strong>
          <div class="repo-list">
            ${repos.repositories.map(repo => `
              <div class="repo-item">
                📁 ${repo.full_name} ${repo.private ? '🔒' : ''}
              </div>
            `).join('')}
          </div>
        </div>
        
        <p>You can now close this window and return to the test interface.</p>
        
        <button onclick="window.close()">Close Window</button>
        
        <script>
          // If opened in a popup, try to communicate back to opener
          if (window.opener) {
            window.opener.postMessage({
              type: 'github-installed',
              installationId: ${installationId},
              account: '${installation.account.login}',
              repos: ${repos.repositories.length}
            }, '*');
          }
        </script>
      </body>
      </html>
    `
    
    return new Response(html, {
      headers: {
        'Content-Type': 'text/html',
      },
    })
    
  } catch (error) {
    console.error('Setup error:', error)
    
    const errorHtml = `
      <!DOCTYPE html>
      <html lang="en">
      <head>
        <meta charset="UTF-8">
        <title>Installation Error</title>
        <style>
          body {
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
            max-width: 600px;
            margin: 100px auto;
            padding: 20px;
            text-align: center;
          }
          .error {
            background: #ef4444;
            color: white;
            padding: 12px 20px;
            border-radius: 8px;
            margin: 20px 0;
          }
        </style>
      </head>
      <body>
        <h1>❌ Installation Error</h1>
        <div class="error">
          ${error.message || 'An error occurred during installation'}
        </div>
        <p>Please try again or contact support.</p>
      </body>
      </html>
    `
    
    return new Response(errorHtml, {
      status: 500,
      headers: {
        'Content-Type': 'text/html',
      },
    })
  }
})