Zaps - Network-visible standalone FiveM resource

INSTALLATION
1. Extract the `zaps` folder into your server's resources directory.
2. Add this line to server.cfg:
   ensure zaps
3. Restart the resource or server.

USAGE
/zaps 1 through /zaps 9

COLOR KEYS
1 = Red
2 = Orange
3 = Yellow
4 = Green
5 = Blue
6 = Purple
7 = Pink
8 = Black
9 = White

FEATURES
- Everyone receives the activation and renders the effect locally.
- Effect lasts 10 seconds.
- No cooldown; players can activate it repeatedly or change colors.
- No framework or third-party dependencies.

NETWORKING NOTE
The server broadcasts the effect activation to all connected clients.
Each client draws the arcs around the target player's networked ped.
A player must be streamed/in range for their ped to be rendered locally;
the effect will appear when that player is available to the client.

VISUAL UPDATE
The electricity now uses orbiting glitter points, twinkling star-shaped
sparkles, and subtle colored light instead of long laser-like arcs.

HEIGHT UPDATE
All sparkle and glow offsets lowered by 0.9 world units to approximate ankle height.
