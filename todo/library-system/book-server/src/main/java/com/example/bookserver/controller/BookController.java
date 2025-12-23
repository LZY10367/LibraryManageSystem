package com.example.bookserver.controller;

import com.example.bookserver.entity.Book;
import com.example.bookserver.service.BookService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;
import java.util.List;

@RestController
@RequestMapping("/api/books")
@CrossOrigin(origins = "*")  // 允许跨域
public class BookController {

    @Autowired
    private BookService bookService;

    /**
     * 查询所有书籍（支持按书名搜索）
     * GET /api/books?title=xxx
     */
    @GetMapping
    public List<Book> list(@RequestParam(required = false) String title) {
        return bookService.searchByTitle(title);
    }

    /**
     * 根据ID查询书籍
     * GET /api/books/1
     */
    @GetMapping("/{id}")
    public Book getById(@PathVariable Long id) {
        return bookService.getById(id);
    }

    /**
     * 新增书籍
     * POST /api/books
     */
    @PostMapping
    public boolean save(@RequestBody Book book) {
        return bookService.save(book);
    }

    /**
     * 修改书籍
     * PUT /api/books/1
     */
    @PutMapping("/{id}")
    public boolean update(@PathVariable Long id, @RequestBody Book book) {
        book.setId(id);
        return bookService.updateById(book);
    }

    /**
     * 删除书籍
     * DELETE /api/books/1
     */
    @DeleteMapping("/{id}")
    public boolean delete(@PathVariable Long id) {
        return bookService.removeById(id);
    }
}
