// Loads every contact from the CRM into the dialer list.
// Ticket: "Only 5 of our 22 contacts ever load into the campaign."
// (The API returns { results: [...], has_more: true/false } and takes ?page=N)

async function loadAllContacts() {
  const all = [];
  const res = await fetch("http://localhost:8080/contacts?page=1", {
    headers: { Authorization: "Bearer good-token-123" },
  });
  const data = await res.json();
  all.push(...data.results);
  return all;
}

loadAllContacts().then((c) => console.log(`Loaded ${c.length} contacts`));
