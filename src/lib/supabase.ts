import { createClient } from "@supabase/supabase-js";
const SUPABASE_URL = "https://lbfbilqzskqfrybvjqty.supabase.co";
const API_KEY = "sb_publishable_Q6CQnwC5ViS5WD2gDGYY0g_mGxAk3oG";

const supabase = createClient(SUPABASE_URL, API_KEY);

export default supabase;