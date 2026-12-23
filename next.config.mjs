/** @type {import('next').NextConfig} */
const nextConfig = {
  reactCompiler: true,
  // Arma .next/standalone: un server.js con solo lo necesario para correr la app
  output: "standalone",
};

export default nextConfig;