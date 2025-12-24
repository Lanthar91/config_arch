import { serve } from "https://deno.land/std@0.168.0/http/server.ts"
import { createClient } from "https://esm.sh/@supabase/supabase-js@2"

console.log("Hello from Functions!")

serve(async (req) => {
  try {
    const { content } = await req.json()
    
    // Stub LLM logic
    // In reality, you'd call OpenAI or similar here
    const structured = {
      title: content.split('\n')[0].substring(0, 50) || "Untitled",
      type: "Note", // Default type
      project: "Inbox", // Default project
      data: { original_length: content.length }
    }

    // Initialize Supabase Client
    const supabaseUrl = Deno.env.get('SUPABASE_URL') ?? ''
    const supabaseKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? ''
    const supabase = createClient(supabaseUrl, supabaseKey)

    // Get User from JWT
    const authHeader = req.headers.get('Authorization')
    if (!authHeader) {
      return new Response(JSON.stringify({ error: 'No authorization header' }), { status: 401 })
    }
    
    const token = authHeader.replace('Bearer ', '')
    const { data: { user }, error: userError } = await supabase.auth.getUser(token)

    if (userError || !user) {
      return new Response(JSON.stringify({ error: 'Unauthorized', details: userError }), { status: 401 })
    }

    // Save to structured_items
    const { data, error } = await supabase
      .from('structured_items')
      .insert({
        user_id: user.id,
        title: structured.title,
        type: structured.type,
        project: structured.project,
        data: structured.data
      })
      .select()

    if (error) {
      throw error
    }

    return new Response(
      JSON.stringify({ success: true, data }),
      { headers: { "Content-Type": "application/json" } },
    )
  } catch (error) {
    return new Response(JSON.stringify({ error: error.message }), { status: 500 })
  }
})
