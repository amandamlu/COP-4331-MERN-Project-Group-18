require('dotenv').config();

const {
    parseEmailWithLLM
} = require('./services/llmEmailParser');

const emails = [
    {
        subject: 'An update on your application',
        body: `Thank you for taking the time to apply
        for our Software Engineer Intern position
        at Google. After careful consideration,
        we have decided to move forward with other
        candidates.`
    },
    {
        subject: 'Application received - 48392',
        body: `Hi Marco,

        We have received your application for
        Machine Learning Intern at Apple.

        Application reference: 48392.

        Our recruitment team will be in touch.`
    },
    {
        subject: 'Welcome to our talent community',
        body: `Thank you for subscribing to Microsoft's
        career newsletter. Explore our latest
        opportunities on our careers website.`
    },
    {
        subject: 'Congratulations!',
        body: `On behalf of Amazon, we are pleased
        to formally offer you the position of
        Software Development Engineer Intern.`
    }
];

async function main() {
    for (const email of emails) {
        console.log('\nTesting:', email.subject);

        const result = await parseEmailWithLLM(email);

        console.log(JSON.stringify(result, null, 2));
    }
}

main().catch(console.error);