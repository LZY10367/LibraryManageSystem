package com.example.bookserver.service;

import com.baomidou.mybatisplus.extension.service.IService;
import com.example.bookserver.entity.Book;
import java.util.List;

public interface BookService extends IService<Book> {

    /**
     * 根据书名搜索书籍
     */
    List<Book> searchByTitle(String title);
}
