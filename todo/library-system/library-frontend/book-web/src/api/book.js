import axios from 'axios'

// 创建axios实例
const request = axios.create({
  baseURL: 'http://localhost:8080/api',
  timeout: 5000
})

// 获取书籍列表（支持搜索）
export function getBookList(title) {
  return request({
    url: '/books',
    method: 'get',
    params: { title }
  })
}

// 根据ID获取书籍
export function getBookById(id) {
  return request({
    url: `/books/${id}`,
    method: 'get'
  })
}

// 新增书籍
export function addBook(data) {
  return request({
    url: '/books',
    method: 'post',
    data
  })
}

// 修改书籍
export function updateBook(id, data) {
  return request({
    url: `/books/${id}`,
    method: 'put',
    data
  })
}

// 删除书籍
export function deleteBook(id) {
  return request({
    url: `/books/${id}`,
    method: 'delete'
  })
}
