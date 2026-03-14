const BASE_URL = ''

export async function get(url, params = {}) {
  const query = new URLSearchParams(params).toString()
  const fullUrl = query ? `${BASE_URL}${url}?${query}` : `${BASE_URL}${url}`
  const res = await fetch(fullUrl)
  if (!res.ok) {
    throw new Error(`HTTP error! status: ${res.status}`)
  }
  const text = await res.text()
  return text ? JSON.parse(text) : {}
}

export async function post(url, data) {
  const res = await fetch(`${BASE_URL}${url}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(data)
  })
  if (!res.ok) {
    throw new Error(`HTTP error! status: ${res.status}`)
  }
  const text = await res.text()
  return text ? JSON.parse(text) : {}
}

export async function put(url, data) {
  const res = await fetch(`${BASE_URL}${url}`, {
    method: 'PUT',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(data)
  })
  if (!res.ok) {
    throw new Error(`HTTP error! status: ${res.status}`)
  }
  const text = await res.text()
  return text ? JSON.parse(text) : {}
}

export async function del(url) {
  const res = await fetch(`${BASE_URL}${url}`, { method: 'DELETE' })
  return res.status === 200 ? {} : res.json()
}
