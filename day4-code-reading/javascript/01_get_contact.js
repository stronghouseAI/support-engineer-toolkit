// Fetches a contact from the CRM to show on the agent's screen.
// Ticket: "The contact panel just says [object Promise] instead of the customer's name."

async function getContact(id) {
  const res = await fetch(`https://crm.example.com/api/contacts/${id}`, {
    headers: { Authorization: `Bearer ${process.env.CRM_TOKEN}` },
  });
  return res.json();
}

function showContact(id) {
  const contact = getContact(id);
  document.getElementById("contact-name").textContent = contact.name || String(contact);
}
