# SinPlay sync server

Chhota Node.js server jo Long Distance mode mein dono phones ko sync rakhta hai
(room code, turn, points, pause). **Video call isme nahi hoti**, wo Telegram par chalti hai.

- Koi database nahi, koi account nahi. Rooms sirf memory mein rehte hain aur band hote hi mit jaate hain.
- 2 players per room, 6 akshar ka code, reconnect support (net jaye to seat 15 minute tak safe).
- Jisne pause kiya, sirf wahi resume kar sakta hai (safe word ka respect).

## Local test (apne PC par)

```bash
cd server
npm install
npm test        # 15 checks, 2 fake players poora game khelte hain
npm start       # ws://localhost:8080
```

Android emulator se local server: app ke Settings mein `ws://10.0.2.2:8080` daalo
(setup.sh debug build mein plain ws:// allow kar deta hai).

## Free deploy (Render.com)

1. Is project ko GitHub par daalo (ya sirf `server/` folder).
2. render.com > New > **Web Service** > repo chuno. Root Directory: `server`.
3. Build: `npm install`, Start: `npm start`, Plan: Free.
4. Deploy hone par address milega, jaise `https://sinplay-xxxx.onrender.com`.
5. App mein Settings > Long Distance server mein `wss://sinplay-xxxx.onrender.com` daalo.

Free plan par server 15 minute idle rehne par so jata hai. Pehla connect 30-60 second le sakta hai
(app is liye 60 second tak wait karti hai). Zyada users ya hamesha-on chahiye to paid plan ya
Fly.io / Railway / koi bhi VPS use karo. Dockerfile bhi diya hai.

## Docker

```bash
docker build -t sinplay-server .
docker run -p 8080:8080 sinplay-server
```

Production mein hamesha HTTPS/WSS ke peeche chalao (Render, Fly, Cloudflare sab ye khud dete hain).

## Protocol (short)

Client → server (JSON): `create`, `join`, `rejoin`, `limits`, `start`, `roll`, `accept`, `decline`,
`swap`, `pause`, `resume`, `finish`, `react`, `leave`, `ping`.
Server → client: `joined`, `state` (poora snapshot har badlav par), `react`, `gone`, `error`, `pong`.
