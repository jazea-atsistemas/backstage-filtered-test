// plugins/rag-ai/src/routes.ts
import { Router } from 'express';
import { CatalogClient } from '@backstage/catalog-client';
import { SystemMessage, HumanMessage } from '@langchain/core/messages';
// import type { PluginEndpointDiscovery } from '@backstage/backend-common'; // or coreServices

// ... imports from previous block ...

export function createRouter({ vectorStore, llm, config }: any): Router {
  const router = Router();

  // Endpoint to index the catalog (Trigger this manually or via a schedule)
  router.post('/index', async (_req: any, res) => {
    const catalogUrl = config.getString('backend.baseUrl'); 
    const catalogClient = new CatalogClient({ discoveryApi: { getBaseUrl: () => Promise.resolve(`${catalogUrl}/api/catalog`) }});
    
    // Fetch all entities
    const authHeader = _req.headers.authorization || '';
    if (!authHeader) {
      return res.status(401).json({ error: 'Unauthorized' });
    }
    const entities = await catalogClient.getEntities({}, { token: authHeader?.replace(/^Bearer /, '') });    

    // Prepare documents for LangChain
    const docs = entities.items.map(entity => ({
      pageContent: `${entity.metadata.name} ${entity.metadata.description} ${JSON.stringify(entity.spec)}`,
      metadata: { 
        entityRef: entity.metadata.name, 
        kind: entity.kind,
        namespace: entity.metadata.namespace 
      },
    }));

    // Add to vector store
    await vectorStore.addDocuments(docs);
    
    return res.json({ status: 'indexed', count: docs.length });
  });

  // Endpoint to Chat/RAG
  router.post('/query', async (req, res) => {
    const { question } = req.body;

    // 1. Retriever Step: Find relevant entities
    const results = await vectorStore.similaritySearch(question, 5);
    
    // 2. Context Building
    const contextText = results.map((r: { pageContent: string }) => r.pageContent).join('\n\n');

    // 3. Generation Step
    const prompt = `You are a Backstage assistant. Answer the question based on the context below.
    Context: ${contextText}
    Question: ${question}`;

    const response = await llm.invoke([
      new SystemMessage(prompt),
      new HumanMessage(question),
    ]);

    res.json({ 
      answer: response.content,
      sources: results.map((r: { metadata: any }) => r.metadata)
    });
  });

  return router;
}
