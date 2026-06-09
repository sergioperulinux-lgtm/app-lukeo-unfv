class SupabaseConfig {
  static const url = 'https://eqjdmtrvwqaxnjzjmcjv.supabase.co';
  static const key = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImVxamRtdHJ2d3FheG5qemptY2p2Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3Nzg1ODk4MTYsImV4cCI6MjA5NDE2NTgxNn0.e0XN5r6G4yA73RiHbtaB58l65L0qRzzAlYHs48IDukg';

  static void validate() {
    if (url.isEmpty || key.isEmpty) {
      throw Exception(
          'Faltan las variables SUPABASE_URL o SUPABASE_PUBLISHABLE_KEY.');
    }
  }
}