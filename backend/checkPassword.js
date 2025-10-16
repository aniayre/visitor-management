// checkPassword.js
import bcrypt from 'bcryptjs';
const storedHash = '$2a$10$...'; // from DB
const plainPassword = 'yourPlainPassword';

(async () => {
  const ok = await bcrypt.compare(plainPassword, storedHash);
  console.log('Password match?', ok);
})();