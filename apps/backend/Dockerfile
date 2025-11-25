FROM node:20-alpine

WORKDIR /usr/src/app

COPY package.json package-lock.json* ./
RUN npm install --production

COPY src ./src

ENV PORT=4000
EXPOSE 4000

CMD ["npm", "start"]
