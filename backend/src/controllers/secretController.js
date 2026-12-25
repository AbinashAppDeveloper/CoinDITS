const secretService = require('../services/secretService');

const getSecret = (req, res) => {
    try {
        const decodedMessage = secretService.decodeSecret();

        return res.status(200).json({
            success: true,
            data: {
                message: decodedMessage,
            },
        });
    } catch (error) {
        console.error('Secret decoding error:', error.message);

        return res.status(500).json({
            success: false,
            message: 'Unable to decode secret message',
        });
    }
};

module.exports = { getSecret };