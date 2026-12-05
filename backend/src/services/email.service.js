
const nodemailer = require('nodemailer');
const env = require('../config/env');

let transporter;

function getTransporter() {
  if (!transporter) {
    if (!env.SMTP_HOST || !env.SMTP_USER || !env.SMTP_PASS || !env.SMTP_FROM) {
      if (env.NODE_ENV === 'test') return null;
      throw new Error('SMTP is not configured');
    }

    transporter = nodemailer.createTransport({
      host: env.SMTP_HOST,
      port: env.SMTP_PORT,
      secure: env.SMTP_SECURE,
      auth: {
        user: env.SMTP_USER,
        pass: env.SMTP_PASS
      },
      connectionTimeout: 10000,
      greetingTimeout: 10000,
      socketTimeout: 15000
    });
  }

  return transporter;
}


function getEmailContent(code, purpose, ttlMinutes) {
  const titles = {
    signup: 'Verify your email address',
    login: 'Verify your sign-in',
    password_reset: 'Reset your password'
  };

  const descriptions = {
    signup: 'Thanks for creating an account. Use the verification code below to verify your email address.',
    login: 'We received a request to sign in to your account. Use the code below to complete your sign-in.',
    password_reset: 'We received a request to reset your password. Use the code below to continue.'
  };

  const title = titles[purpose] || 'Email verification';
  const description = descriptions[purpose] ||
    'Use the verification code below to continue.';

  const year = new Date().getFullYear();

  const text = `
${title}

${description}

Your verification code: ${code}

This code expires in ${ttlMinutes} minutes.

If you did not request this, you can safely ignore this email.
  `.trim();

  const html = `
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>${title}</title>
</head>

<body style="
  margin: 0;
  padding: 0;
  background-color: #F4F8F8;
  font-family: Arial, Helvetica, sans-serif;
  color: #25253A;
">

  <table width="100%" cellpadding="0" cellspacing="0" border="0"
    style="background-color: #F4F8F8; padding: 35px 15px;">
    <tr>
      <td align="center">

        <table width="100%" cellpadding="0" cellspacing="0" border="0"
          style="
            max-width: 520px;
            background-color: #FFFFFF;
            border-radius: 14px;
            overflow: hidden;
          ">

          <!-- Header -->
          <tr>
            <td align="center" style="
              background-color: #0F766E;
              padding: 30px 20px;
            ">
              <h1 style="
                margin: 0;
                color: #FFFFFF;
                font-size: 27px;
                font-weight: 700;
                letter-spacing: 1px;
              ">
                CAIRN
              </h1>

              <p style="
                margin: 8px 0 0;
                color: #D5F5F0;
                font-size: 13px;
              ">
                Secure account verification
              </p>
            </td>
          </tr>

          <!-- Content -->
          <tr>
            <td style="padding: 35px 30px 20px;">

              <h2 style="
                margin: 0 0 14px;
                color: #25253A;
                font-size: 22px;
                font-weight: 700;
              ">
                ${title}
              </h2>

              <p style="
                margin: 0;
                color: #667085;
                font-size: 15px;
                line-height: 1.7;
              ">
                ${description}
              </p>

              <!-- OTP -->
              <table width="100%" cellpadding="0" cellspacing="0" border="0"
                style="margin: 30px 0;">
                <tr>
                  <td align="center" style="
                    background-color: #F0FDFA;
                    border: 1px solid #CCFBF1;
                    border-radius: 10px;
                    padding: 25px 15px;
                  ">

                    <p style="
                      margin: 0 0 12px;
                      color: #64748B;
                      font-size: 12px;
                      font-weight: 600;
                      letter-spacing: 1.5px;
                      text-transform: uppercase;
                    ">
                      Your verification code
                    </p>

                    <h1 style="
                      margin: 0;
                      color: #0F766E;
                      font-size: 34px;
                      font-weight: 700;
                      letter-spacing: 9px;
                    ">
                      ${code}
                    </h1>

                  </td>
                </tr>
              </table>

              <p style="
                margin: 0;
                color: #667085;
                font-size: 14px;
                line-height: 1.7;
                text-align: center;
              ">
                This code will expire in
                <strong style="color: #0F766E;">
                  ${ttlMinutes} minutes
                </strong>.
              </p>

              <!-- Security Notice -->
              <table width="100%" cellpadding="0" cellspacing="0" border="0"
                style="margin-top: 30px;">
                <tr>
                  <td style="
                    background-color: #FFF8E9;
                    border-left: 3px solid #E9AD43;
                    padding: 14px 16px;
                    border-radius: 4px;
                  ">

                    <p style="
                      margin: 0;
                      color: #80612D;
                      font-size: 13px;
                      line-height: 1.6;
                    ">
                      <strong>Security reminder:</strong>
                      Never share this code with anyone.
                      If you did not request this code, you can safely
                      ignore this email.
                    </p>

                  </td>
                </tr>
              </table>

            </td>
          </tr>

          <!-- Footer -->
          <tr>
            <td align="center" style="
              padding: 22px 20px;
              border-top: 1px solid #EEEEF2;
            ">

              <p style="
                margin: 0 0 7px;
                color: #9999A8;
                font-size: 12px;
              ">
                This is an automated email. Please do not reply.
              </p>

              <p style="
                margin: 0;
                color: #B0B0BC;
                font-size: 11px;
              ">
                &copy; ${year} Cairn. All rights reserved.
              </p>

            </td>
          </tr>

        </table>

      </td>
    </tr>
  </table>

</body>
</html>
  `;

  return { text, html };
}


async function sendOtpEmail(email, code, purpose, ttlMinutes) {
  const transport = getTransporter();

  if (!transport) return;

  const subjects = {
    signup: 'Verify your Cairn account',
    login: 'Your Cairn sign-in code',
    password_reset: 'Reset your Cairn password'
  };

  const subject = subjects[purpose] || 'Your Cairn verification code';
  const { text, html } = getEmailContent(code, purpose, ttlMinutes);

  await transport.sendMail({
    from: env.SMTP_FROM,
    to: email,
    subject,
    text,
    html
  });
}

module.exports = { sendOtpEmail };
