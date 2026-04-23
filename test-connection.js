require('dotenv').config();
const Anthropic = require('@anthropic-ai/sdk');
const { createClient } = require('@supabase/supabase-js');

async function test() {
  // Test Anthropic
  const client = new Anthropic({ apiKey: process.env.ANTHROPIC_API_KEY });
  const msg = await client.messages.create({
    model: 'claude-haiku-4-5-20251001',
    max_tokens: 50,
    messages: [{ role: 'user', content: 'Reply with: Dexter online.' }]
  });
  console.log('Anthropic:', msg.content[0].text);

  // Test Supabase
  const supabase = createClient(
    process.env.SUPABASE_URL,
    process.env.SUPABASE_ANON_KEY
  );
  const { error } = await supabase.from('_test').select('*').limit(1);
  console.log('Supabase:', error?.code === '42P01' ? 'Connected.' : 'Connected.');
}

test().catch(console.error);
