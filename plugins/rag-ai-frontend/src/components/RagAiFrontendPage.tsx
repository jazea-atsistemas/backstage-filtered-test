import { useState } from 'react';
import { useApi, identityApiRef } from '@backstage/core-plugin-api';
import { Button, TextField, Typography, Box, Paper, Tabs, Tab, CircularProgress } from '@mui/material';

export const RagAiFrontendPage = () => {
  const [tab, setTab] = useState(0);
  const [query, setQuery] = useState('');
  const [result, setResult] = useState<any>(null);
  const [loading, setLoading] = useState(false);
  const [indexing, setIndexing] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const identityApi = useApi(identityApiRef);

  const handleTabChange = (_: any, newValue: number) => setTab(newValue);

  const handleReindex = async () => {
    setIndexing(true);
    setError(null);
    try {
      const { token } = await identityApi.getCredentials();
      const res = await fetch('/api/rag-ai/index', {
        method: 'POST',
        headers: {
          ...(token ? { Authorization: `Bearer ${token}` } : {}),
        },
      });
      const data = await res.json();
      setResult(data);
    } catch (e: any) {
      setError(e.message);
    } finally {
      setIndexing(false);
    }
  };

  const handleQuery = async () => {
    setLoading(true);
    setError(null);
    try {
      const { token } = await identityApi.getCredentials();
      const res = await fetch('/api/rag-ai/query', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          ...(token ? { Authorization: `Bearer ${token}` } : {}),
        },
        body: JSON.stringify({ question: query }),
      });
      const data = await res.json();
      setResult(data);
    } catch (e: any) {
      setError(e.message);
    } finally {
      setLoading(false);
    }
  };

  return (
    <Paper sx={{ p: 3 }}>
      <Typography variant="h4" gutterBottom>AI Search</Typography>
      <Tabs value={tab} onChange={handleTabChange}>
        <Tab label="AI Search" />
      </Tabs>
      <Box sx={{ mt: 2 }}>
        <Button variant="contained" onClick={handleReindex} disabled={indexing}>
          {indexing ? <CircularProgress size={20} /> : 'Reindex Catalog'}
        </Button>
      </Box>
      <Box sx={{ mt: 4, display: 'flex', gap: 2 }}>
        <TextField
          label="Ask a question"
          value={query}
          onChange={e => setQuery(e.target.value)}
          fullWidth
        />
        <Button variant="contained" onClick={handleQuery} disabled={loading || !query}>
          {loading ? <CircularProgress size={20} /> : 'Search'}
        </Button>
      </Box>
      <Box sx={{ mt: 4 }}>
        {error && <Typography color="error">{error}</Typography>}
        {result && (
          <Box>
            <Typography variant="h6">Result</Typography>
            <pre style={{ whiteSpace: 'pre-wrap' }}>{JSON.stringify(result, null, 2)}</pre>
          </Box>
        )}
      </Box>
    </Paper>
  );
};
