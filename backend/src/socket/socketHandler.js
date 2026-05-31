const jwt = require('jsonwebtoken');

const socketHandler = (io) => {
  // Auth middleware for socket connections
  io.use((socket, next) => {
    const token = socket.handshake.auth.token;
    if (!token) return next(new Error('Authentication required'));
    try {
      const decoded = jwt.verify(token, process.env.JWT_SECRET);
      socket.userId = decoded.userId;
      next();
    } catch {
      next(new Error('Invalid token'));
    }
  });

  io.on('connection', (socket) => {
    console.log(`Socket connected: ${socket.id} (user: ${socket.userId})`);

    // User joins their own room for personal notifications
    socket.join(socket.userId);

    // Join a live match room
    socket.on('join_match', (matchId) => {
      socket.join(matchId);
      console.log(`User ${socket.userId} joined match room: ${matchId}`);
    });

    // Leave a match room
    socket.on('leave_match', (matchId) => {
      socket.leave(matchId);
    });

    // Client-side ball recording (real-time relay)
    socket.on('ball_recorded', (data) => {
      // Relay to all viewers of the match
      socket.to(data.matchId).emit('ball_update', data);
    });

    socket.on('disconnect', () => {
      console.log(`Socket disconnected: ${socket.id}`);
    });
  });
};

module.exports = socketHandler;
