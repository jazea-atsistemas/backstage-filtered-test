import { createPlugin, createRoutableExtension } from '@backstage/core-plugin-api';
import { rootRouteRef } from './routes';

export const ragAiFrontendPlugin = createPlugin({
  id: 'rag-ai-frontend',
  routes: {
    root: rootRouteRef,
  },
});

export const RagAiFrontendPage = ragAiFrontendPlugin.provide(
  createRoutableExtension({
    name: 'RagAiFrontendPage',
    component: () => import('./components/RagAiFrontendPage').then(m => m.RagAiFrontendPage),
    mountPoint: rootRouteRef,
  }),
);
