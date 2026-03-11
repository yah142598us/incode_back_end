-- MVVM 架構完全教學指南
-- 適用於 .NET 9 Razor Pages / WPF / MAUI
-- 以 Visual Studio 2022 為主

/*
============================================================
[0] MVVM 核心觀念（5分鐘快速入門）
============================================================

MVVM = Model-View-ViewModel

┌─────────────────┐
│      View       │  (UI 層 - XAML / Razor Page / HTML)
│   (Presentation)│
└────────┬────────┘
         │ Data Binding + Command
         │
┌────────▼────────────────┐
│    ViewModel            │  (邏輯層 - 連接 View 與 Model)
│  (Presentation Logic)   │
└────────┬────────────────┘
         │ 通常是 Service / Repository
         │
┌────────▼────────────────┐
│       Model             │  (資料層 - DbContext / Entity)
│   (Business Logic)      │
└─────────────────────────┘

核心原則：
1. View 不直接存取 Model（解耦）
2. ViewModel 獨立於 UI 框架（可測試）
3. 資料雙向綁定（Data Binding）
4. Command 模式（替代 Code-Behind）
*/

/*
============================================================
[1] 建立新 MVVM 專案（WPF 為例）
============================================================

Step 1: 開啟 Visual Studio 2022
- File > New Project
- 搜尋 "WPF Application"
- 選擇 ".NET 9"（如果沒看到，選最新）
- 專案名稱：MyMvvmApp

Step 2: 檢查專案結構（建立後應該看到）
MyMvvmApp/
├── App.xaml              (應用程式進入點)
├── App.xaml.cs
├── MainWindow.xaml       (主視窗 UI)
├── MainWindow.xaml.cs    (Code-Behind)
└── MyMvvmApp.csproj

Step 3: 裝必要的 NuGet 套件
- Tools > NuGet Package Manager > Package Manager Console
- 輸入：
  Install-Package CommunityToolkit.Mvvm
  Install-Package Microsoft.EntityFrameworkCore

Step 4: 建立 MVVM 資料夾結構
MyMvvmApp/
├── Models/               (資料層)
│   ├── User.cs
│   └── Product.cs
├── Views/                (UI 層)
│   ├── MainWindow.xaml
│   └── UserView.xaml
├── ViewModels/           (邏輯層)
│   ├── MainViewModel.cs
│   └── UserViewModel.cs
├── Services/             (服務層，可選)
│   ├── IUserService.cs
│   └── UserService.cs
├── Commands/             (自訂命令)
│   └── RelayCommand.cs
└── App.xaml
*/

/*
============================================================
[2] 第一個 MVVM 專案：計數器應用程式
============================================================

[目標]
建立一個簡單的計數器，點按鈕時數字加 1。
展示 MVVM 的四個核心部分：Model、ViewModel、View、Command。

*/

-- 檔案 1: Model/Counter.cs
/*
namespace MyMvvmApp.Models
{
    public class Counter
    {
        public int Count { get; set; }
        
        public void Increment()
        {
            Count++;
        }
    }
}
*/

-- 檔案 2: Commands/RelayCommand.cs
/*
using System.Windows.Input;

namespace MyMvvmApp.Commands
{
    public class RelayCommand : ICommand
    {
        private readonly Action _execute;
        private readonly Func<bool>? _canExecute;

        public RelayCommand(Action execute, Func<bool>? canExecute = null)
        {
            _execute = execute ?? throw new ArgumentNullException(nameof(execute));
            _canExecute = canExecute;
        }

        public event EventHandler? CanExecuteChanged
        {
            add { CommandManager.RequerySuggested += value; }
            remove { CommandManager.RequerySuggested -= value; }
        }

        public bool CanExecute(object? parameter) => _canExecute?.Invoke() ?? true;

        public void Execute(object? parameter) => _execute();
    }
}
*/

-- 檔案 3: ViewModels/CounterViewModel.cs
/*
using MyMvvmApp.Models;
using MyMvvmApp.Commands;
using System.ComponentModel;
using System.Runtime.CompilerServices;

namespace MyMvvmApp.ViewModels
{
    public class CounterViewModel : INotifyPropertyChanged
    {
        private Counter _counter = new();
        private int _count;

        // INotifyPropertyChanged 事件（UI 會監聽這個事件）
        public event PropertyChangedEventHandler? PropertyChanged;

        // 公開屬性 - UI 會綁定這個
        public int Count
        {
            get => _count;
            set
            {
                if (_count != value)
                {
                    _count = value;
                    OnPropertyChanged();  // 通知 UI 屬性改變
                }
            }
        }

        // Command - UI 會綁定按鈕到這個命令
        public RelayCommand IncrementCommand { get; }

        public CounterViewModel()
        {
            // 初始化命令
            IncrementCommand = new RelayCommand(Increment);
            Count = 0;
        }

        // 按鈕點擊時執行的方法
        private void Increment()
        {
            _counter.Increment();
            Count = _counter.Count;
        }

        // 通知 UI 屬性改變
        protected void OnPropertyChanged([CallerMemberName] string? name = null)
        {
            PropertyChanged?.Invoke(this, new PropertyChangedEventArgs(name));
        }
    }
}
*/

-- 檔案 4: Views/MainWindow.xaml
/*
<Window x:Class="MyMvvmApp.MainWindow"
        xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="計數器應用" Height="300" Width="400"
        WindowStartupLocation="CenterScreen">
    <Grid Background="#F5F5F5">
        <StackPanel VerticalAlignment="Center" HorizontalAlignment="Center">
            <!-- 標題 -->
            <TextBlock Text="計數器" 
                       FontSize="28" 
                       FontWeight="Bold" 
                       Foreground="#333" 
                       Margin="0,0,0,20"/>
            
            <!-- 計數顯示（綁定 Count 屬性） -->
            <TextBlock Text="{Binding Count}" 
                       FontSize="64" 
                       FontWeight="Bold" 
                       Foreground="#0078D4" 
                       TextAlignment="Center" 
                       Margin="0,0,0,30"/>
            
            <!-- 按鈕（綁定 IncrementCommand） -->
            <Button Content="+1" 
                    Command="{Binding IncrementCommand}" 
                    Padding="20,10" 
                    FontSize="18" 
                    Background="#0078D4" 
                    Foreground="White" 
                    Cursor="Hand"/>
        </StackPanel>
    </Grid>
</Window>
*/

-- 檔案 5: Views/MainWindow.xaml.cs
/*
using MyMvvmApp.ViewModels;

namespace MyMvvmApp
{
    public partial class MainWindow : Window
    {
        public MainWindow()
        {
            InitializeComponent();
            // 設定 DataContext 為 ViewModel
            // 這樣 XAML 的 {Binding} 才能找到 ViewModel 的屬性
            DataContext = new CounterViewModel();
        }
    }
}
*/

-- 檔案 6: App.xaml（無需改動，WPF 預設已設定）
/*
<Application x:Class="MyMvvmApp.App"
             xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
             xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
             xmlns:local="clr-namespace:MyMvvmApp"
             StartupUri="MainWindow.xaml">
    <Application.Resources>
    </Application.Resources>
</Application>
*/

/*
============================================================
[3] MVVM 的四個核心層級（深入理解）
============================================================

[Model] - 純商業邏輯，不知道 UI 存在
┌──────────────────────────────────────┐
│  public class Counter                │
│  {                                   │
│      public int Count { get; set; }  │
│      public void Increment() { ... } │
│  }                                   │
└──────────────────────────────────────┘
角色：代表資料和業務規則
特性：
- ? 完全獨立於 UI
- ? 可以在其他應用程式使用（Web API、Console 等）
- ? 不知道 ViewModel 和 View
- ? 不實作 INotifyPropertyChanged

[ViewModel] - 銜接 View 與 Model，獨立於 UI 框架
┌──────────────────────────────────────────────┐
│  public class CounterViewModel               │
│      : INotifyPropertyChanged                │
│  {                                           │
│      private Counter _model;                 │
│      public int Count { get; set; }          │
│      public ICommand IncrementCommand { ... }│
│      public event PropertyChangedEventHandler│
│  }                                           │
└──────────────────────────────────────────────┘
角色：準備資料給 View，處理 UI 邏輯
特性：
- ? 實作 INotifyPropertyChanged（通知 UI）
- ? 公開 Properties 給 UI 綁定
- ? 公開 Commands 給按鈕/事件綁定
- ? 不知道 View 具體是什麼（WPF / MAUI / Web）
- ? 可以單獨測試（Unit Test）

[View] - 純 UI 層，盡量少有 Code-Behind
┌──────────────────────────────────────────────┐
│  <TextBlock Text="{Binding Count}" />        │
│  <Button Command="{Binding IncrementCommand}"│
│                                             │
│  (Code-Behind 最小化，只做 UI 初始化)       │
│  public MainWindow()                        │
│  {                                          │
│      InitializeComponent();                 │
│      DataContext = new CounterViewModel();  │
│  }                                          │
└──────────────────────────────────────────────┘
角色：顯示資料和接受使用者輸入
特性：
- ? {Binding} 綁定 ViewModel 屬性
- ? Command="{Binding ...}" 綁定命令
- ? Code-Behind 盡量少，只做初始化
- ? 不直接呼叫 Model
- ? 不包含業務邏輯

[Command] - 處理使用者操作
┌──────────────────────────────────────────────┐
│  public class RelayCommand : ICommand        │
│  {                                           │
│      private Action _execute;                │
│      public bool CanExecute(object?) { ... } │
│      public void Execute(object?) { ... }    │
│      public event EventHandler? CanExecuteChanged;
│  }                                           │
└──────────────────────────────────────────────┘
角色：將 UI 事件轉換成 ViewModel 方法呼叫
特性：
- ? ICommand 介面標準
- ? CanExecute 控制按鈕啟用/禁用
- ? Execute 執行邏輯
- ? 可綁定到按鈕、菜單、按鍵事件

*/

/*
============================================================
[4] 進階例子：使用者管理應用程式
============================================================

場景：顯示使用者列表，新增/編輯/刪除使用者

[Step 1] Model - User.cs
*/

namespace MyMvvmApp.Models
{
    public class User
    {
        public int Id { get; set; }
        public string Name { get; set; }
        public string Email { get; set; }
    }
}

/*
[Step 2] Service - IUserService.cs + UserService.cs
*/

namespace MyMvvmApp.Services
{
    public interface IUserService
    {
        Task<List<User>> GetUsersAsync();
        Task<User> GetUserAsync(int id);
        Task<User> CreateUserAsync(User user);
        Task<bool> UpdateUserAsync(User user);
        Task<bool> DeleteUserAsync(int id);
    }

    public class UserService : IUserService
    {
        // 模擬資料庫（實務上改成 EF Core）
        private static List<User> _users = new()
        {
            new User { Id = 1, Name = "Alice", Email = "alice@example.com" },
            new User { Id = 2, Name = "Bob", Email = "bob@example.com" }
        };

        public Task<List<User>> GetUsersAsync()
        {
            return Task.FromResult(new List<User>(_users));
        }

        public Task<User> GetUserAsync(int id)
        {
            var user = _users.FirstOrDefault(u => u.Id == id);
            return Task.FromResult(user);
        }

        public Task<User> CreateUserAsync(User user)
        {
            user.Id = _users.Max(u => u.Id) + 1;
            _users.Add(user);
            return Task.FromResult(user);
        }

        public Task<bool> UpdateUserAsync(User user)
        {
            var existing = _users.FirstOrDefault(u => u.Id == user.Id);
            if (existing == null) return Task.FromResult(false);

            existing.Name = user.Name;
            existing.Email = user.Email;
            return Task.FromResult(true);
        }

        public Task<bool> DeleteUserAsync(int id)
        {
            var user = _users.FirstOrDefault(u => u.Id == id);
            if (user == null) return Task.FromResult(false);

            _users.Remove(user);
            return Task.FromResult(true);
        }
    }
}

/*
[Step 3] ViewModel - UserListViewModel.cs
*/

namespace MyMvvmApp.ViewModels
{
    using System.Collections.ObjectModel;
    using System.ComponentModel;
    using System.Runtime.CompilerServices;
    using MyMvvmApp.Commands;
    using MyMvvmApp.Models;
    using MyMvvmApp.Services;

    public class UserListViewModel : INotifyPropertyChanged
    {
        private readonly IUserService _userService;
        private ObservableCollection<User> _users = new();
        private User _selectedUser;
        private bool _isLoading;

        public ObservableCollection<User> Users
        {
            get => _users;
            set { _users = value; OnPropertyChanged(); }
        }

        public User SelectedUser
        {
            get => _selectedUser;
            set { _selectedUser = value; OnPropertyChanged(); }
        }

        public bool IsLoading
        {
            get => _isLoading;
            set { _isLoading = value; OnPropertyChanged(); }
        }

        public RelayCommand LoadUsersCommand { get; }
        public RelayCommand AddUserCommand { get; }
        public RelayCommand DeleteUserCommand { get; }

        public UserListViewModel(IUserService userService)
        {
            _userService = userService;
            LoadUsersCommand = new RelayCommand(async () => await LoadUsers());
            AddUserCommand = new RelayCommand(AddUser);
            DeleteUserCommand = new RelayCommand(DeleteUser, CanDelete);
        }

        private async Task LoadUsers()
        {
            IsLoading = true;
            try
            {
                var users = await _userService.GetUsersAsync();
                Users = new ObservableCollection<User>(users);
            }
            finally
            {
                IsLoading = false;
            }
        }

        private void AddUser()
        {
            var newUser = new User { Name = "新使用者", Email = "new@example.com" };
            Users.Add(newUser);
        }

        private bool CanDelete() => SelectedUser != null;

        private void DeleteUser()
        {
            if (SelectedUser != null)
            {
                Users.Remove(SelectedUser);
            }
        }

        public event PropertyChangedEventHandler PropertyChanged;

        protected void OnPropertyChanged([CallerMemberName] string name = null)
        {
            PropertyChanged?.Invoke(this, new PropertyChangedEventArgs(name));
        }
    }
}

/*
[Step 4] View - UserListView.xaml
*/

<UserControl x:Class="MyMvvmApp.Views.UserListView"
             xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
             xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
    <Grid>
        <!-- 標題 -->
        <TextBlock Text="使用者列表" 
                   FontSize="24" 
                   FontWeight="Bold" 
                   Margin="10"/>

        <!-- 進度指示器 -->
        <ProgressBar IsIndeterminate="True" 
                     Visibility="{Binding IsLoading, Converter={StaticResource BoolToVis}}" 
                     Height="3" 
                     VerticalAlignment="Top"/>

        <!-- 工具列 -->
        <StackPanel Orientation="Horizontal" 
                    VerticalAlignment="Top" 
                    Margin="10,50,10,0">
            <Button Content="加載使用者" 
                    Command="{Binding LoadUsersCommand}" 
                    Padding="10" 
                    Margin="0,0,10,0"/>
            <Button Content="新增" 
                    Command="{Binding AddUserCommand}" 
                    Padding="10" 
                    Margin="0,0,10,0"/>
            <Button Content="刪除" 
                    Command="{Binding DeleteUserCommand}" 
                    Padding="10"/>
        </StackPanel>

        <!-- 使用者列表 -->
        <DataGrid ItemsSource="{Binding Users}" 
                  SelectedItem="{Binding SelectedUser}" 
                  Margin="10,100,10,10" 
                  AutoGenerateColumns="False">
            <DataGrid.Columns>
                <DataGridTextColumn Header="ID" 
                                   Binding="{Binding Id}" 
                                   Width="50"/>
                <DataGridTextColumn Header="名稱" 
                                   Binding="{Binding Name}" 
                                   Width="150"/>
                <DataGridTextColumn Header="信箱" 
                                   Binding="{Binding Email}" 
                                   Width="200"/>
            </DataGrid.Columns>
        </DataGrid>
    </Grid>
</UserControl>

/*
============================================================
[5] MVVM 中的 Data Binding（資料綁定）
============================================================

綁定模式：
1. OneWay（預設）
   ViewModel → View（單向）
   例：<TextBlock Text="{Binding Count}" />
   
2. TwoWay
   ViewModel ? View（雙向）
   例：<TextBox Text="{Binding Name, Mode=TwoWay}" />
   
3. OneWayToSource
   View → ViewModel（反向）
   例：<TextBlock Text="{Binding Something, Mode=OneWayToSource}" />

4. OneTime
   ViewModel → View（只一次，不會自動更新）
   例：<TextBlock Text="{Binding CreatedAt, Mode=OneTime}" />

綁定物件類型：
- Property：{Binding PropertyName}
- Command：Command="{Binding CommandName}"
- 轉換器：{Binding Value, Converter={StaticResource ConverterName}}
- 相對路徑：{Binding DataContext.Property, RelativeSource={RelativeSource ...}}

*/

/*
============================================================
[6] MVVM 常用的進階技巧
============================================================

[技巧 1] 使用 CommunityToolkit.Mvvm
簡化 INotifyPropertyChanged 的寫法
*/

using CommunityToolkit.Mvvm.ComponentModel;
using CommunityToolkit.Mvvm.Input;

namespace MyMvvmApp.ViewModels
{
    public partial class SimpleCounterViewModel : ObservableObject
    {
        [ObservableProperty]
        private int count;

        [RelayCommand]
        public void Increment()
        {
            Count++;
        }
    }
}

/*
這樣就不用寫 PropertyChanged 事件和 OnPropertyChanged 方法了！
*/

/*
[技巧 2] 依賴注入 (Dependency Injection)
在 App.xaml.cs 設定 DI 容器
*/

using Microsoft.Extensions.DependencyInjection;
using MyMvvmApp.Services;
using MyMvvmApp.ViewModels;

namespace MyMvvmApp
{
    public partial class App : Application
    {
        private IServiceProvider _serviceProvider;

        public override void OnStartup(StartupEventArgs e)
        {
            base.OnStartup(e);

            var services = new ServiceCollection();

            // 註冊服務
            services.AddScoped<IUserService, UserService>();
            services.AddScoped<UserListViewModel>();

            _serviceProvider = services.BuildServiceProvider();

            // 設定主視窗的 DataContext
            MainWindow.DataContext = _serviceProvider.GetRequiredService<UserListViewModel>();
        }
    }
}

/*
[技巧 3] 測試 ViewModel（Unit Test）
MVVM 的好處：ViewModel 獨立於 UI，可以輕易測試
*/

using Xunit;
using Moq;
using MyMvvmApp.ViewModels;
using MyMvvmApp.Services;

public class UserListViewModelTests
{
    [Fact]
    public async Task LoadUsers_ShouldPopulateUsers()
    {
        // Arrange
        var mockService = new Mock<IUserService>();
        mockService.Setup(s => s.GetUsersAsync())
            .ReturnsAsync(new List<User> 
            { 
                new User { Id = 1, Name = "Test User" } 
            });

        var viewModel = new UserListViewModel(mockService.Object);

        // Act
        await viewModel.LoadUsers();

        // Assert
        Assert.Single(viewModel.Users);
        Assert.Equal("Test User", viewModel.Users.First().Name);
    }
}

/*
============================================================
[7] MVVM 在 incode2 專案的應用
============================================================

你們的 incode2 是 Razor Pages + Web API 架構。
MVVM 在這邊的應用方式略有不同（因為 Razor Pages 和 WPF 不同）：

[對應關係]
- Model：incode2/Models/Content.cs 等
- ViewModel：incode2/Dtos/Content/* (ContentDto、ContentListResponseDto)
- View：incode2/Pages/Content* (Razor Pages)
- Command：incode2/ApiControllers/Content/* 的 HTTP Endpoint
- Service：incode2/Services/Contents/ContentService.cs

[例子：內容列表頁面]
View (Razor Page):
  @page "/content"
  @model ContentListModel
  
  @foreach (var item in Model.Contents)
  {
      <div>@item.Title</div>
  }

Model (Code-Behind - PageModel):
  public class ContentListModel : PageModel
  {
      private readonly IContentService _contentService;
      
      public List<ContentDto> Contents { get; set; }
      
      public async Task OnGetAsync()
      {
          Contents = await _contentService.GetContents(...);
      }
  }

Service (Business Logic):
  public class ContentService
  {
      public async Task<List<ContentDto>> GetContents(...)
      {
          // 查詢 DB，投影成 DTO
      }
  }

*/

/*
============================================================
[8] MVVM 架構圖總結
============================================================

       USER INTERACTION
              │
              ▼
    ┌─────────────────┐
    │  View (UI)      │
    │ - MainWindow    │
    │ - UserListView  │
    └────────┬────────┘
             │ Binding + Command
             │
    ┌────────▼──────────────────┐
    │ ViewModel                 │
    │ - CounterViewModel        │
    │ - UserListViewModel       │
    │ - Properties (INotify)    │
    │ - Commands (ICommand)     │
    └────────┬──────────────────┘
             │ 呼叫
    ┌────────▼──────────────────┐
    │ Service / Repository      │
    │ - UserService             │
    │ - ContentService          │
    └────────┬──────────────────┘
             │ 查詢
    ┌────────▼──────────────────┐
    │ Model (Data)              │
    │ - User                    │
    │ - Content                 │
    │ - DbContext               │
    └───────────────────────────┘

好處：
? 解耦：每層獨立，改一層不影響其他層
? 可測試：ViewModel 和 Service 可以單元測試
? 重用：ViewModel 可用於不同 View（WPF / Web / Mobile）
? 維護：邏輯清晰，新人容易上手

*/

/*
============================================================
[9] 建立第一個 MVVM 專案的完整步驟
============================================================

Step 1: 新建 WPF 專案
  File > New Project > WPF App (.NET)
  名稱：MyMvvmApp
  Framework：.NET 9

Step 2: 裝 NuGet 套件
  Tools > NuGet Package Manager > Package Manager Console
  Install-Package CommunityToolkit.Mvvm
  Install-Package System.ComponentModel.DataAnnotations

Step 3: 建立資料夾結構
  Models/
  ViewModels/
  Views/
  Services/
  Commands/

Step 4: 建立 Model（Models/Counter.cs）
  public class Counter
  {
      public int Count { get; set; }
      public void Increment() => Count++;
  }

Step 5: 建立 ViewModel（ViewModels/CounterViewModel.cs）
  using CommunityToolkit.Mvvm.ComponentModel;
  using CommunityToolkit.Mvvm.Input;
  
  public partial class CounterViewModel : ObservableObject
  {
      [ObservableProperty]
      private int count;
      
      [RelayCommand]
      public void Increment() => Count++;
  }

Step 6: 建立 View（MainWindow.xaml）
  <Button Content="+1" Command="{Binding IncrementCommand}" />
  <TextBlock Text="{Binding Count}" />

Step 7: 在 Code-Behind 設定 DataContext（MainWindow.xaml.cs）
  public MainWindow()
  {
      InitializeComponent();
      DataContext = new CounterViewModel();
  }

Step 8: 執行並測試！

*/

/*
============================================================
[10] 常見問題與解答
============================================================

Q1: ViewModel 可以直接改 UI 嗎？
A: 不可以！ViewModel 應該獨立於 UI 框架。
   正確做法：ViewModel 發動 PropertyChanged 事件，UI 自動更新。

Q2: 為什麼要分 Model 和 ViewModel？
A: Model 是純商業邏輯，可以在 Console / Web API 共用。
   ViewModel 是 UI 專用，只為了方便 UI 綁定。

Q3: Command 和 事件處理器 有什麼差別？
A: Command：
   - 可綁定、可禁用、可測試
   - 推薦用在 MVVM
   事件處理器（如 Click）：
   - Code-Behind 中處理
   - MVVM 中應避免

Q4: INotifyPropertyChanged 一定要實作嗎？
A: 是。UI 要知道屬性改變，才能自動更新。
   如果用 CommunityToolkit.Mvvm，會自動產生。

Q5: ObservableCollection 和 List 的差別？
A: ObservableCollection：
   - 會通知 UI 項目新增/刪除
   - 推薦用在 ItemsSource
   List：
   - 靜態集合，改變不會通知
   - 如果內容改變，要重新指定 ObservableCollection

*/

/*
============================================================
[11] 學習資源推薦
============================================================

微軟官方教學：
https://learn.microsoft.com/en-us/xamarin/xamarin-forms/enterprise-patterns/mvvm

CommunityToolkit.Mvvm 文檔：
https://learn.microsoft.com/en-us/dotnet/communitytoolkit/mvvm/

WPF 官方指南：
https://learn.microsoft.com/en-us/dotnet/desktop/wpf/

推薦書籍：
《MVVM in Xamarin.Forms》
《WPF 4.5 Unleashed》

進階主題：
- 值轉換器（ValueConverter）
- 附加行為（AttachedBehavior）
- 路由命令（RoutedCommand）
- 樣式和主題

*/
