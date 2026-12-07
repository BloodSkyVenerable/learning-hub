# Lesson 1: Pseudocode, Core Concepts & Linked List Architecture

- **Date:** 2026-12-05 06:56
- **Status:** ongoing
- **Tags:** Programming

## What is Pseudocode?

Simply put, pseudocode is an informal way to write steps for an algorithm for humans to understand. It doesn't follow a specific syntax, but it can borrow structure from known languages like Python, Java, etc.

An example of using pseudocode to describe the FizzBuzz algorithm:

```python
def fizzbuzz():
    for i in range(1, 101):
        print_number = True
        if i is divisible by 3:
            print "Fizz"
            print_number = False
        if i is divisible by 5:
            print "Buzz"
            print_number = False
        if print_number:
            print i
        print a newline
```

## Algorithms

Algorithms are the steps taken to solve a problem. There are 2 phases to solving a problem using algorithms:
- Design
- Code (Implementation)

## Data Structures

A data structure is a way to store and organize values. Different data structures are used to solve different problems.

## Linked List Architecture and Types

A linked list organizes items dynamically across memory. Every item in a linked list is called a node, and each node consists of two parts:
- Data
- Pointer

The pointer refers to the next node. The **first node** in the sequence is called the **head**, and the **last node** is called the **tail**.

Linked lists are classified into two types depending on the number of pointers per node:

- **Singly linked list**: one pointer per node facing forward (**unidirectional**)

```text
┌──────┬──────┐      ┌──────┬──────┐      ┌──────┬──────┐
│ Data │ next │ ───→ │ Data │ next │ ───→ │ Data │ next │ ───→ None (X)
└──────┴──────┘      └──────┴──────┘      └──────┴──────┘
       ↑                                         ↑
     head                                      tail
```

Use cases:
1. Linear pipelines
2. Basic queues
3. Call stacks

- **Doubly linked list**: two pointers per node facing forward and backward (**bidirectional**)

```text
                  head↓                                     tail↓
None (X) ◄─ [prev│Data│next] ◄─► [prev│Data│next] ◄─► [prev│Data│next] ─► None (X)
```

Use cases:
1. Web browser history
2. Music playlist navigation

> [!NOTE]
> The difference between an array and a linked list is that arrays need a **contiguous block of RAM**. Linked lists can exist in any available memory—pointers link each **physical address** into a **contiguous logical sequence**.

## Implementing a Linked List

### 1. Node class

The first step is to make a `Node` class that acts as the blueprint for our nodes:

```python
class Node:
    def __init__(self, data):
        self.data = data
        self.next = None  # next has no value initially
```

### 2. LinkedList class

Make a `LinkedList` class which acts as the blueprint for a linked list:

```python
class LinkedList:
    def __init__(self):
        self.head = None
        self.tail = None
```

## Implementing Linked List Methods (inside `LinkedList`)

### 1. `insert_at_beginning`

```python
def insert_at_beginning(self, data):
    new_node = Node(data)
    if self.head:
        new_node.next = self.head
        self.head = new_node
    else:
        self.tail = new_node
        self.head = new_node
```

### 2. `insert_at_end`

```python
def insert_at_end(self, data):
    new_node = Node(data)
    if self.head:
        self.tail.next = new_node
        self.tail = new_node
    else:
        self.head = new_node
        self.tail = new_node
```

### 3. `search`

```python
def search(self, data):
    current_node = self.head
    while current_node:
        if current_node.data == data:
            return True
        else:
            current_node = current_node.next
    return False
```

### Some other methods

- `remove_at_beginning()`
- `remove_at_end()`
- `insert_at()`
- `remove_at()`

## Example of Using `LinkedList`

```python
ll = LinkedList()
ll.insert_at_beginning(10)  # value of 10 becomes head and tail
ll.insert_at_beginning(5)   # [5 -> 10]
ll.insert_at_end(20)        # [5 -> 10 -> 20]
ll.insert_at_end(30)        # [5 -> 10 -> 20 -> 30]

# search results
print("Search 20:", ll.search(20))  # True
print("Search 99:", ll.search(99))  # False
```

## References

- DataCamp Course: [**Data Structures and Algorithms in Python**](https://app.datacamp.com/learn/courses/data-structures-and-algorithms-in-python)
