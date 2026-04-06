import SwiftUI
import Charts
import SwiftData

struct HomeView: View {
    @EnvironmentObject var viewModel: TransactionViewModel
    @Query var transactions:[Transaction]
    
    var userTransactions: [Transaction] {
        transactions.filter { $0.userId == viewModel.currentUser.id }
    }
    
    var totalIncome: Double {
        userTransactions
            .filter { $0.type == .income }
            .reduce(0) { $0 + $1.amount }
    }

    var totalExpense: Double {
        userTransactions
            .filter { $0.type == .expense }
            .reduce(0) { $0 + $1.amount }
    }

    var totalSavings: Double {
        userTransactions
            .filter { $0.type == .savings }
            .reduce(0) { $0 + $1.amount }
    }

    var balance: Double {
        totalIncome - totalExpense - totalSavings
    }
    
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 25) {
                
                // MARK: - HEADER
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Welcome back,")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        Text(viewModel.currentUser.name)
                            .font(.system(.title2, design: .rounded).bold())
                    }
                    Spacer()
                    Button { } label: {
                        Image(systemName: "person.crop.circle.fill")
                            .font(.title)
                            .foregroundStyle(.blue.gradient)
                    }
                }
                .padding(.horizontal)
                .padding(.top, 10)
                
                // MARK: - BALANCE CARD
                BalanceCard(balance: balance)
                
                // MARK: - QUICK STATS GRID
                HStack(spacing: 12) {
                    StatCard(title: "Income", value: totalIncome, color: .green, icon: "arrow.down.left")
                    StatCard(title: "Expense", value: totalExpense, color: .red, icon: "arrow.up.right")
                    StatCard(title: "Savings", value: totalSavings, color: .blue, icon: "leaf.fill")
                }
                .padding(.horizontal)
                
                // MARK: - CATEGORY BREAKDOWN (NEW VISUAL)
                VStack(alignment: .leading, spacing: 15) {
                    Text("Top Spending Categories")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    HStack(spacing: 20) {
                        // Small Donut Chart
                        HomeCategoryPieChart(transactions: userTransactions)
                            .frame(width: 120, height: 120)
                        
                        // Legend for the Top 3
                        VStack(alignment: .leading, spacing: 8) {
                            ForEach(viewModel.getTopCategories(from: userTransactions, userId: viewModel.currentUser.id).prefix(3), id: \.category) { item in
                                HStack {
                                    Circle().fill(Color.blue.opacity(0.6)).frame(width: 8, height: 8)
                                    Text(item.category).font(.caption).foregroundColor(.secondary)
                                    Spacer()
                                    Text("\(viewModel.convertToBase(amountINR:item.amount))").font(.caption.bold())
                                }
                            }
                        }
                    }
                    .padding(20)
                    .background(Color.gray.opacity(0.05))
                    .cornerRadius(20)
                    .padding(.horizontal)
                }
                
                // MARK: - BUDGET LIMIT PROGRESS (Requirement 3: Engagement)
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Monthly Budget")
                            .font(.headline)
                        Spacer()
                        Text("\(Int((totalExpense / viewModel.spendingLimit) * 100))%") // 20k is mock limit
                            .font(.subheadline.bold())
                            .foregroundColor(totalExpense > viewModel.spendingLimit ? .red : .primary)
                    }
                    
                    ProgressView(value: totalExpense, total: viewModel.spendingLimit)
                        .tint(totalExpense > 20000 ? .red : .blue)
                        .scaleEffect(x: 1, y: 2, anchor: .center)
                    
                    Text("\(viewModel.convertToBase(amountINR:totalExpense)) spent of \(viewModel.convertToBase(amountINR:viewModel.spendingLimit)) limit")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(Color.gray.opacity(0.05))
                .cornerRadius(20)
                .padding(.horizontal)

                // MARK: - SMART COMPARISON INSIGHT
                ComparisonInsightCard(transactions: userTransactions)
                    .padding(.horizontal)
            }
            .padding(.bottom, 30)
        }
        .background(Color(.systemBackground))
    }
}

// MARK: - NEW VISUAL ELEMENT: Donut Chart
struct HomeCategoryPieChart: View {
    @EnvironmentObject var viewModel: TransactionViewModel
    var transactions:[Transaction]
    
    var body: some View {
        Chart(viewModel.getTopCategories(from: transactions, userId: viewModel.currentUser.id), id: \.category) { item in
            SectorMark(
                angle: .value("Amount", item.amount),
                innerRadius: .ratio(0.6),
                angularInset: 1.5
            )
            .cornerRadius(5)
            .foregroundStyle(by: .value("Category", item.category))
        }
        .chartLegend(.hidden)
    }
}
// MARK: - REUSABLE COMPONENTS

struct BalanceCard: View {
    @EnvironmentObject var viewModel: TransactionViewModel
    var balance: Double
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Total Balance")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.7))
                    Text("\(viewModel.convertToBase(amountINR: balance))")
                        .font(.system(size: 38, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                }
                Spacer()
                Image(systemName: "creditcard.fill")
                    .font(.title)
                    .foregroundColor(.white.opacity(0.3))
            }
            
            HStack {
                Text("Ayush's Penny Card")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.6))
                Spacer()
                Text("VISA")
                    .font(.caption.italic().bold())
                    .foregroundColor(.white)
            }
        }
        .padding(25)
        .background(
            RoundedRectangle(cornerRadius: 25)
                .fill(LinearGradient(colors: [.black, Color(white: 0.2)], startPoint: .topLeading, endPoint: .bottomTrailing))
        )
        .padding(.horizontal)
        .shadow(color: .black.opacity(0.15), radius: 10, x: 0, y: 5)
    }
}

struct StatCard: View {
    @EnvironmentObject var viewModel: TransactionViewModel
    var title: String
    var value: Double
    var color: Color
    var icon: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: icon)
                .font(.caption.bold())
                .foregroundColor(color)
                .padding(8)
                .background(color.opacity(0.1))
                .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption2)
                    .foregroundColor(.secondary)
                Text("\(viewModel.convertToBase(amountINR: value))")
                    .font(.system(.subheadline, design: .rounded).bold())
                    .foregroundColor(.primary)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.gray.opacity(0.05))
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.gray.opacity(0.1), lineWidth: 1)
        )
    }
}

struct ComparisonInsightCard: View {
    @EnvironmentObject var viewModel: TransactionViewModel
    var transactions: [Transaction]
    
    // Logic is computed here, avoiding the 'subscript' error in the body
    private var stats: (current: Double, previous: Double, percent: Double) {
        viewModel.getComparisonData(
            from: transactions,
            userId: viewModel.currentUser.id,
            scope: .weekly
        )
    }
    
    var body: some View {
        HStack(spacing: 15) {
            ZStack {
                Circle()
                    // Red if spending increased, Green if decreased
                    .fill(stats.percent > 0 ? Color.red.opacity(0.1) : Color.green.opacity(0.1))
                    .frame(width: 50, height: 50)
                
                Image(systemName: stats.percent > 0 ? "arrow.up.right" : "arrow.down.right")
                    .foregroundColor(stats.percent > 0 ? .red : .green)
                    .font(.title3.bold())
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Weekly Insight")
                    .font(.caption.bold())
                    .foregroundColor(.secondary)
                
                // Text reflects the dynamic calculation
                Text("You spent \(abs(Int(stats.percent)))% \(stats.percent > 0 ? "more" : "less") than last week")
                    .font(.subheadline.weight(.medium))
            }
            Spacer()
        }
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(20)
    }
}

#Preview {
    HomeView().environmentObject(TransactionViewModel())
}
