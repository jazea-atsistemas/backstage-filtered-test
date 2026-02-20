// plugins/rag-ai/src/plugin.ts
import {
  coreServices,
  createBackendPlugin,
} from '@backstage/backend-plugin-api';
import { ChatOpenAI } from '@langchain/openai';
import { PGVectorStore } from '@langchain/community/vectorstores/pgvector';
import { OpenAIEmbeddings } from '@langchain/openai';
import { createRouter } from './routes';

export const ragAiPlugin = createBackendPlugin({
  pluginId: 'rag-ai',
  register(env) {
    env.registerInit({
      deps: {
        config: coreServices.rootConfig,
        logger: coreServices.logger,
        httpRouter: coreServices.httpRouter,
        // You might need the database service dependency if using Backstage's DB
      },
      async init({ config, logger, httpRouter }) {
        
        // 1. Configure LLM and Vector Store
        const llm = new ChatOpenAI({
          configuration: { baseURL: config.getString('backend.baseUrl') }, // Optional if using local
        });

        // Assuming you use the standard Backstage Postgres DB
        const pgConfig = config.getConfig('backend.database.connection');
        const pgVectorStore = await PGVectorStore.initialize(
          new OpenAIEmbeddings(),
          {
            postgresConnectionOptions: {
              host: pgConfig.getString('host'),
              port: pgConfig.getOptionalNumber('port') || 5432,
              user: pgConfig.getString('user'),
              password: pgConfig.getString('password'),
              database: "backstage_plugin_rag-ai",
            },
            tableName: 'backstage_vectors',
            columns: {
              idColumnName: 'id',
              vectorColumnName: 'vector',
              contentColumnName: 'content',
              metadataColumnName: 'metadata',
            },
          },
        );

        // 2. Setup API Router
        httpRouter.use(
          createRouter({
            config,
            logger,
            vectorStore: pgVectorStore,
            llm,
          }),
        );
      },
    });
  },
});
