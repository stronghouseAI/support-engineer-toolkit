// Decides whether to show the "call connected" badge.
// Ticket: "The badge shows 'Connected' even when the call never connected."
// The telephony API sends duration as a STRING, e.g. { "duration": "0" }

function isConnected(call) {
  if (call.duration) {
    return true;
  }
  return false;
}

console.log(isConnected({ duration: "0" }));   // expected false
console.log(isConnected({ duration: "73" }));  // expected true
