// supabase/functions/github-api/index.ts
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

const CORS_HEADERS = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
}

Deno.serve(async (req) => {
  // Handle CORS preflight
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: CORS_HEADERS })
  }
  
  try {
    const { action, installationId, owner, repo, path, content, message, branch } = await req.json()
    
    if (!action) {
      return new Response(
        JSON.stringify({ error: 'Missing action parameter' }),
        { status: 400, headers: { ...CORS_HEADERS, 'Content-Type': 'application/json' } }
      )
    }
    
    // Handle different actions
    switch (action) {
      case 'list-installations': {
        // List all installations in our database
        const { data, error } = await supabase
          .from('github_installations')
          .select('*')
          .order('created_at', { ascending: false })
        
        if (error) throw error
        
        return new Response(
          JSON.stringify({ installations: data }),
          { headers: { ...CORS_HEADERS, 'Content-Type': 'application/json' } }
        )
      }
      
      case 'list-repos': {
        // List repositories for an installation
        if (!installationId) {
          return new Response(
            JSON.stringify({ error: 'Missing installationId' }),
            { status: 400, headers: { ...CORS_HEADERS, 'Content-Type': 'application/json' } }
          )
        }
        
        const octokit = await app.getInstallationOctokit(Number(installationId))
        
        const { data } = await octokit.request('GET /installation/repositories', {
          per_page: 100,
          headers: {
            'X-GitHub-Api-Version': '2022-11-28',
          },
        })
        
        return new Response(
          JSON.stringify({ 
            repositories: data.repositories.map(r => ({
              id: r.id,
              full_name: r.full_name,
              name: r.name,
              private: r.private,
              default_branch: r.default_branch,
              html_url: r.html_url,
            }))
          }),
          { headers: { ...CORS_HEADERS, 'Content-Type': 'application/json' } }
        )
      }
      
      case 'read-file': {
        // Read a file from a repository
        if (!installationId || !owner || !repo || !path) {
          return new Response(
            JSON.stringify({ error: 'Missing required parameters' }),
            { status: 400, headers: { ...CORS_HEADERS, 'Content-Type': 'application/json' } }
          )
        }
        
        const octokit = await app.getInstallationOctokit(Number(installationId))
        
        try {
          const { data } = await octokit.request('GET /repos/{owner}/{repo}/contents/{path}', {
            owner,
            repo,
            path,
            ref: branch,
            headers: {
              'X-GitHub-Api-Version': '2022-11-28',
            },
          })
          
          if (Array.isArray(data)) {
            // It's a directory
            return new Response(
              JSON.stringify({ 
                type: 'directory',
                files: data.map(f => ({
                  name: f.name,
                  path: f.path,
                  type: f.type,
                  size: f.size,
                }))
              }),
              { headers: { ...CORS_HEADERS, 'Content-Type': 'application/json' } }
            )
          }
          
          // It's a file - decode content
          const decodedContent = data.content ? atob(data.content) : ''
          
          return new Response(
            JSON.stringify({
              type: 'file',
              content: decodedContent,
              sha: data.sha,
              size: data.size,
              encoding: data.encoding,
            }),
            { headers: { ...CORS_HEADERS, 'Content-Type': 'application/json' } }
          )
        } catch (error) {
          if (error.status === 404) {
            return new Response(
              JSON.stringify({ error: 'File not found' }),
              { status: 404, headers: { ...CORS_HEADERS, 'Content-Type': 'application/json' } }
            )
          }
          throw error
        }
      }
      
      case 'write-file': {
        // Write/update a file in a repository
        if (!installationId || !owner || !repo || !path || !content || !message) {
          return new Response(
            JSON.stringify({ error: 'Missing required parameters' }),
            { status: 400, headers: { ...CORS_HEADERS, 'Content-Type': 'application/json' } }
          )
        }
        
        const octokit = await app.getInstallationOctokit(Number(installationId))
        
        // First, try to get the file to see if it exists
        let sha = undefined
        try {
          const { data: existingFile } = await octokit.request('GET /repos/{owner}/{repo}/contents/{path}', {
            owner,
            repo,
            path,
            ref: branch,
            headers: {
              'X-GitHub-Api-Version': '2022-11-28',
            },
          })
          
          if (!Array.isArray(existingFile)) {
            sha = existingFile.sha
          }
        } catch (error) {
          // File doesn't exist, that's OK for new files
          if (error.status !== 404) throw error
        }
        
        // Encode content to base64
        const encodedContent = btoa(content)
        
        // Create or update the file
        const { data } = await octokit.request('PUT /repos/{owner}/{repo}/contents/{path}', {
          owner,
          repo,
          path,
          message,
          content: encodedContent,
          sha, // Include SHA if updating existing file
          branch,
          headers: {
            'X-GitHub-Api-Version': '2022-11-28',
          },
        })
        
        return new Response(
          JSON.stringify({
            commit: {
              sha: data.commit.sha,
              message: data.commit.message,
              url: data.commit.html_url,
            },
            content: {
              path: data.content.path,
              sha: data.content.sha,
            },
          }),
          { headers: { ...CORS_HEADERS, 'Content-Type': 'application/json' } }
        )
      }
      
      case 'list-files': {
        // List all files in a repository (using git tree)
        if (!installationId || !owner || !repo) {
          return new Response(
            JSON.stringify({ error: 'Missing required parameters' }),
            { status: 400, headers: { ...CORS_HEADERS, 'Content-Type': 'application/json' } }
          )
        }
        
        const octokit = await app.getInstallationOctokit(Number(installationId))
        
        // Get default branch
        const { data: repoData } = await octokit.request('GET /repos/{owner}/{repo}', {
          owner,
          repo,
          headers: {
            'X-GitHub-Api-Version': '2022-11-28',
          },
        })
        
        const defaultBranch = branch || repoData.default_branch
        
        // Get the tree
        const { data: tree } = await octokit.request('GET /repos/{owner}/{repo}/git/trees/{tree_sha}', {
          owner,
          repo,
          tree_sha: defaultBranch,
          recursive: '1',
          headers: {
            'X-GitHub-Api-Version': '2022-11-28',
          },
        })
        
        const files = tree.tree
          .filter(item => item.type === 'blob')
          .map(item => ({
            path: item.path,
            size: item.size,
            sha: item.sha,
          }))
        
        return new Response(
          JSON.stringify({
            default_branch: defaultBranch,
            files,
            truncated: tree.truncated,
          }),
          { headers: { ...CORS_HEADERS, 'Content-Type': 'application/json' } }
        )
      }
      
      default:
        return new Response(
          JSON.stringify({ error: `Unknown action: ${action}` }),
          { status: 400, headers: { ...CORS_HEADERS, 'Content-Type': 'application/json' } }
        )
    }
    
  } catch (error) {
    console.error('API error:', error)
    
    return new Response(
      JSON.stringify({ 
        error: error.message || 'Internal server error',
        details: error.response?.data || {}
      }),
      { 
        status: error.status || 500, 
        headers: { ...CORS_HEADERS, 'Content-Type': 'application/json' } 
      }
    )
  }
})