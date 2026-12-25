
const ENCRYPTED_PAYLOAD = `
EAEbZRQXZB5yEBcRCnJrYwU8U3EiZBtYPDMlKlJxMCcqUjQtanhjOSZkLUQ0MWQoXjIoN3hDJixkO1g4LTd4V
j8nZCtSNDBkOlglK2RvGjUiPXhHIyonPRc8LDI9RHEsKnhYPyZkO18wMTB0FyIrKy9ZcSI3eEc0MSc9WSVjJzBW
PyQheFEjLCl4QzkmZCtDMDEwdhcEMCF4QyYsZDtYPSw2KxcwLSB4RDksM3hDOSZkPl4/
Iih4RzQxJz1ZJWMiN0VxJiU7X3EgKzFZcTYqPFIjYzAwUnEgLDlFJW0=
`;

const XOR_KEY = 'CDX7Q';

function decodeSecret() {
  const encoded = ENCRYPTED_PAYLOAD.replace(/\s/g, '');
  const encryptedBuffer = Buffer.from(encoded, 'base64');
  const keyBuffer = Buffer.from(XOR_KEY, 'utf8');

  const decodedBuffer = Buffer.alloc(encryptedBuffer.length);

  for (let i = 0; i < encryptedBuffer.length; i++) {
    decodedBuffer[i] =
      encryptedBuffer[i] ^ keyBuffer[i % keyBuffer.length];
  }

  return decodedBuffer.toString('utf8');
}

module.exports = { decodeSecret };
