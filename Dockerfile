# Imagen base: Node 24 sobre Debian, versión liviana
FROM node:24-slim

# Carpeta de trabajo dentro del contenedor
WORKDIR /app

# Primero solo package.json y package-lock.json, para aprovechar la caché
COPY package*.json ./

# Instala las dependencias exactas del package-lock.json
RUN npm ci

# Copia el resto del código, menos lo que diga .dockerignore
COPY . .

# Compila Next.js para producción
RUN npm run build

# La app escucha en el puerto 3000
EXPOSE 3000

# Comando que corre cuando arranca el contenedor
CMD ["npm", "start"]