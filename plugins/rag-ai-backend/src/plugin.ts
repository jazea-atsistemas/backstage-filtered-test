// plugins/rag-ai/src/plugin.ts
import {
  coreServices,
  createBackendPlugin,
} from '@backstage/backend-plugin-api';
import { PGVectorStore } from '@langchain/community/vectorstores/pgvector';
import { ChatBedrockConverse, BedrockEmbeddings } from '@langchain/aws';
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
        // 1. Configure LLM and Vector Store using Amazon Bedrock
        const bedrockRegion =
          config.getOptionalString('ragAi.bedrock.region') ??
          config.getOptionalString('genai.bedrock.region');
        const bedrockModelId =
          config.getOptionalString('ragAi.bedrock.modelId') ??
          config.getOptionalString('genai.bedrock.modelId');
        const bedrockEmbeddingModelId =
          config.getOptionalString('ragAi.bedrock.embeddingModelId') ??
          config.getOptionalString('genai.bedrock.embeddingModelId');

        if (!bedrockRegion || !bedrockModelId || !bedrockEmbeddingModelId) {
          throw new Error(
            'Missing Bedrock configuration. Please set ragAi.bedrock.region, ragAi.bedrock.modelId and ragAi.bedrock.embeddingModelId (or corresponding genai.* keys).',
          );
        }

        const llm = new ChatBedrockConverse({
          region: bedrockRegion,
          model: bedrockModelId,
        });

        // Assuming you use the standard Backstage Postgres DB
        const pgConfig = config.getConfig('backend.database.connection');
        const pgVectorStore = await PGVectorStore.initialize(
          new BedrockEmbeddings({
            region: bedrockRegion,
            model: bedrockEmbeddingModelId,
          }),
          {
            postgresConnectionOptions: {
              host: pgConfig.getString('host'),
              port: pgConfig.getOptionalNumber('port') || 5432,
              user: pgConfig.getString('user'),
              password: pgConfig.getString('password'),
              database: 'backstage_plugin_rag-ai',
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
