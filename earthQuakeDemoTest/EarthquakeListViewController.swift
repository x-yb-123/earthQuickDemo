import UIKit
import Combine

/// View controller displaying a list of earthquakes in a table view
class EarthquakeListViewController: UIViewController {
    
    /// Table view for displaying earthquake list
    private let tableView = UITableView()
    /// ViewModel managing earthquake data
    private let viewModel = EarthquakeViewModel()
    /// Set to store Combine subscriptions
    private var cancellables = Set<AnyCancellable>()
    
    /// Refresh control for pull-to-refresh functionality
    private let refreshControl = UIRefreshControl()
    /// Activity indicator for loading state
    private let activityIndicator = UIActivityIndicatorView(style: .large)
    
    /// Callback when an earthquake is selected
    var didSelectEarthquake: ((EarthquakeFeature) -> Void)?
    
    /// Called after the controller's view is loaded into memory
    override func viewDidLoad() {
        super.viewDidLoad()
        setupViews()
        setupTableView()
        setupBindings()
        viewModel.fetchEarthquakes()
    }
    
    /// Configures the main view and activity indicator
    private func setupViews() {
        title = "Earthquakes"
        view.backgroundColor = .systemBackground
        
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(activityIndicator)
        
        NSLayoutConstraint.activate([
            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
    
    /// Configures the table view with constraints and refresh control
    private func setupTableView() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.register(EarthquakeCell.self, forCellReuseIdentifier: EarthquakeCell.reuseIdentifier)
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 80
        tableView.refreshControl = refreshControl
        view.addSubview(tableView)
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])
        
        refreshControl.addTarget(self, action: #selector(refreshData), for: .valueChanged)
    }
    
    /// Sets up Combine bindings for ViewModel state changes
    private func setupBindings() {
        viewModel.$isLoading
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isLoading in
                self?.activityIndicator.isHidden = !isLoading
                self?.refreshControl.endRefreshing()
            }
            .store(in: &cancellables)
        
        viewModel.$earthquakes
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.tableView.reloadData()
            }
            .store(in: &cancellables)
        
        viewModel.$error
            .receive(on: DispatchQueue.main)
            .sink { [weak self] error in
                if let error = error {
                    self?.showError(message: error.localizedDescription)
                }
            }
            .store(in: &cancellables)
    }
    
    /// Triggers a refresh of earthquake data
    @objc private func refreshData() {
        viewModel.fetchEarthquakes()
    }
    
    /// Displays an error alert to the user
    /// - Parameter message: Error message to display
    private func showError(message: String) {
        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

// MARK: - UITableViewDataSource

extension EarthquakeListViewController: UITableViewDataSource {
    
    /// Returns the number of rows in the table view
    func tableView(_ tableView: UITableView,
                   numberOfRowsInSection section: Int) -> Int {
        viewModel.numberOfEarthquakes
    }
    
    /// Configures and returns a cell for the specified index path
    func tableView(_ tableView: UITableView, cellForRowAt
                   indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: EarthquakeCell.reuseIdentifier,
                                                       for: indexPath) as? EarthquakeCell,
              let earthquake = viewModel.earthquake(at: indexPath.row) else {
            return UITableViewCell()
        }
        cell.configure(with: earthquake)
        return cell
    }
}

// MARK: - UITableViewDelegate

extension EarthquakeListViewController: UITableViewDelegate {
    
    /// Handles cell selection
    func tableView(_ tableView: UITableView,
                   didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        if let earthquake = viewModel.earthquake(at: indexPath.row) {
            didSelectEarthquake?(earthquake)
        }
    }
}
